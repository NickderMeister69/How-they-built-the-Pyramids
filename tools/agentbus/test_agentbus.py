"""Tests für den Agentbus (ohne MCP-Paket): python tools/agentbus/test_agentbus.py"""
import os
import sys
import tempfile
import unittest
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import server as bus  # noqa: E402


def _claim_in_process(db, agent, tid):
    """Läuft in einem eigenen Prozess mit eigener Verbindung."""
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import server as b
    con = b.connect(db)
    try:
        b.claim_task(con, agent, tid)
        return agent
    except b.BusError:
        return None
    finally:
        con.close()


class BusTestBase(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.db = os.path.join(self.tmp.name, "bus.db")
        self.con = bus.connect(self.db)

    def tearDown(self):
        self.con.close()
        self.tmp.cleanup()


class AgentbusTest(BusTestBase):
    def test_nachricht_hin_und_gelesen(self):
        bus.send_message(self.con, "claude", "kirocodex", "Hallo", "info")
        msgs = bus.read_messages(self.con, "kirocodex")
        self.assertEqual([m["text"] for m in msgs], ["Hallo"])
        self.assertEqual(bus.read_messages(self.con, "kirocodex"), [])
        self.assertEqual(len(bus.read_messages(self.con, "kirocodex", only_unread=False)), 1)
        self.assertEqual(bus.read_messages(self.con, "claude"), [])

    def test_ungueltige_nachrichten(self):
        for to, text, kind in [("claude", "x", "info"), ("fremd", "x", "info"),
                               ("kirocodex", "x", "befehl"), ("kirocodex", "  ", "info"),
                               ("kirocodex", "api_key=abcdefgh12345", "info"),
                               ("kirocodex", "nimm sk-abcdefghijklmnopqrstuv", "info")]:
            with self.assertRaises(bus.BusError, msg=(to, text, kind)):
                bus.send_message(self.con, "claude", to, text, kind)

    def test_ablauf_mit_ergebnis_an_ersteller(self):
        tid = bus.create_task(self.con, "claude", "Test", "Beschreibung", "kirocodex")["id"]
        with self.assertRaises(bus.BusError):
            bus.claim_task(self.con, "claude", tid)  # für kirocodex bestimmt
        bus.claim_task(self.con, "kirocodex", tid)
        bus.update_task(self.con, "kirocodex", tid, "in_progress", "läuft")
        t = bus.complete_task(self.con, "kirocodex", tid, "fertig")
        self.assertEqual((t["status"], t["result"]), ("done", "fertig"))
        msgs = bus.read_messages(self.con, "claude")
        # Übernahme und Abschluss melden sich von selbst beim Ersteller
        self.assertEqual([(m["kind"], m["task_id"]) for m in msgs], [("status", tid), ("result", tid)])
        self.assertEqual([x["id"] for x in bus.list_tasks(self.con, "claude", "done")["tasks"]], [tid])

    def test_nur_bearbeiter_darf_aendern(self):
        tid = bus.create_task(self.con, "claude", "T", "D")["id"]
        with self.assertRaises(bus.BusError):
            bus.update_task(self.con, "kirocodex", tid, "in_progress")  # noch nicht übernommen
        bus.claim_task(self.con, "claude", tid)
        with self.assertRaises(bus.BusError):
            bus.claim_task(self.con, "kirocodex", tid)
        with self.assertRaises(bus.BusError):
            bus.update_task(self.con, "kirocodex", tid, "in_progress")
        with self.assertRaises(bus.BusError):
            bus.complete_task(self.con, "kirocodex", tid, "geklaut")
        with self.assertRaises(bus.BusError):
            bus.update_task(self.con, "claude", tid, "done")  # done nur über complete_task
        bus.complete_task(self.con, "claude", tid, "ok")
        with self.assertRaises(bus.BusError):
            bus.complete_task(self.con, "claude", tid, "nochmal")

    def test_freigeben_und_neu_uebernehmen(self):
        tid = bus.create_task(self.con, "claude", "T", "D")["id"]
        bus.claim_task(self.con, "claude", tid)
        t = bus.update_task(self.con, "claude", tid, "open", "keine Zeit")
        self.assertEqual((t["status"], t["owner"]), ("open", None))
        self.assertEqual(bus.claim_task(self.con, "kirocodex", tid)["owner"], "kirocodex")

    def test_lease_laeuft_ab(self):
        tid = bus.create_task(self.con, "claude", "T", "D")["id"]
        t0 = 1_000_000.0
        bus.claim_task(self.con, "kirocodex", tid, now=t0)
        lease = bus.lease_sec()
        with self.assertRaises(bus.BusError):
            bus.claim_task(self.con, "claude", tid, now=t0 + lease - 1)
        # update verlängert die Lease
        bus.update_task(self.con, "kirocodex", tid, "in_progress", now=t0 + lease - 1)
        with self.assertRaises(bus.BusError):
            bus.claim_task(self.con, "claude", tid, now=t0 + lease + 1)
        # Agent meldet sich nicht mehr: nach Ablauf wieder frei
        later = t0 + 2 * lease + 10
        self.assertEqual(bus.list_tasks(self.con, "claude", "open", now=later)["tasks"][0]["id"], tid)
        self.assertEqual(bus.claim_task(self.con, "claude", tid, now=later)["owner"], "claude")
        # der alte Bearbeiter darf nicht mehr abschließen
        with self.assertRaises(bus.BusError):
            bus.complete_task(self.con, "kirocodex", tid, "zu spät", now=later + 1)

    def test_parallele_uebernahme_nur_einer_gewinnt(self):
        for _ in range(3):
            tid = bus.create_task(self.con, "claude", "Rennen", "D")["id"]
            agents = ["claude", "kirocodex"] * 4
            with ProcessPoolExecutor(max_workers=8) as ex:
                winners = [w for w in ex.map(_claim_in_process, [self.db] * 8, agents, [tid] * 8) if w]
            self.assertEqual(len(winners), 1, winners)
            self.assertEqual(bus.list_tasks(self.con, "claude")["tasks"][-1]["owner"], winners[0])


class AgentStatusTest(BusTestBase):
    def test_inaktiv_wird_nicht_aktiv_gezeigt(self):
        tid = bus.create_task(self.con, "claude", "T", "D")["id"]
        bus.seen(self.con, "kirocodex", now=1000.0)
        bus.claim_task(self.con, "kirocodex", tid, now=1000.0)
        st = bus.list_tasks(self.con, "claude", now=1000.0 + 5000)
        self.assertEqual(st["zuletzt_gesehen_vor_s"], {"claude": None, "kirocodex": 5000})
        t = st["tasks"][0]  # Lease abgelaufen: frei statt „in Arbeit“
        self.assertEqual((t["status"], t["owner"], t["lease_rest_s"]), ("open", None, None))

    def test_liste_kuerzt_texte(self):
        tid = bus.create_task(self.con, "claude", "T", "x" * 500)["id"]
        self.assertLess(len(bus.list_tasks(self.con, "claude")["tasks"][0]["description"]), 210)
        self.assertEqual(len(bus.claim_task(self.con, "kirocodex", tid)["description"]), 500)

    def test_ergebnis_bleibt_kompakt(self):
        tid = bus.create_task(self.con, "claude", "T", "D")["id"]
        bus.claim_task(self.con, "kirocodex", tid)
        with self.assertRaises(bus.BusError):
            bus.complete_task(self.con, "kirocodex", tid, "x" * (bus.RESULT_MAX + 1))

    def test_wait_kehrt_bei_nachricht_zurueck(self):
        os.environ["AGENTBUS_DB"] = self.db
        try:
            self.assertEqual(bus.wait("claude", 0), 2)
            bus.send_message(self.con, "kirocodex", "claude", "da", "info")
            self.assertEqual(bus.wait("claude", 0), 0)
        finally:
            del os.environ["AGENTBUS_DB"]


if __name__ == "__main__":
    unittest.main(verbosity=2)
