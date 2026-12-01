extends Node
## Netzwerk-Sitzung: Host (Listen-Server) oder Client über ENet/UDP.
## Keine Server- oder Relay-Kosten: der Host-PC ist der Server.
## Erreichbarkeit: UPnP-Portfreigabe (automatisch), manuelle Portweiterleitung
## oder ein kostenloses virtuelles LAN (z. B. Tailscale, ZeroTier, Radmin VPN).

signal hosting_started
signal joined
signal join_failed(reason: String)
signal server_lost
signal upnp_finished(ok: bool, external_ip: String)

const DEFAULT_PORT := 24680
const MAX_PLAYERS := 8

var port := DEFAULT_PORT
var is_host := false
var external_ip := ""
var upnp_ok := false
var _upnp: UPNP
var _upnp_thread: Thread

func _ready() -> void:
	multiplayer.connected_to_server.connect(func(): joined.emit())
	multiplayer.connection_failed.connect(func(): join_failed.emit("Verbindung fehlgeschlagen (Host nicht erreichbar?)"))
	multiplayer.server_disconnected.connect(func(): server_lost.emit())

func host(p_port: int = DEFAULT_PORT, use_upnp := true) -> Error:
	close()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(p_port, MAX_PLAYERS - 1)
	if err != OK:
		return err
	peer.host.compress(ENetConnection.COMPRESS_RANGE_CODER)
	multiplayer.multiplayer_peer = peer
	port = p_port
	is_host = true
	hosting_started.emit()
	if use_upnp and DisplayServer.get_name() != "headless":
		_upnp_thread = Thread.new()
		_upnp_thread.start(_upnp_work)
	return OK

func join(ip: String, p_port: int) -> Error:
	close()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(ip, p_port)
	if err != OK:
		return err
	peer.host.compress(ENetConnection.COMPRESS_RANGE_CODER)
	multiplayer.multiplayer_peer = peer
	port = p_port
	is_host = false
	return OK

func close() -> void:
	if multiplayer.multiplayer_peer != null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer):
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	if _upnp != null and upnp_ok:
		_upnp.delete_port_mapping(port, "UDP")
	upnp_ok = false
	is_host = false

func is_online() -> bool:
	var p := multiplayer.multiplayer_peer
	return p != null and not (p is OfflineMultiplayerPeer) and p.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

func _upnp_work() -> void:
	_upnp = UPNP.new()
	var ok := false
	var ext := ""
	if _upnp.discover(2000, 2) == UPNP.UPNP_RESULT_SUCCESS and _upnp.get_gateway() and _upnp.get_gateway().is_valid_gateway():
		var r := _upnp.add_port_mapping(port, port, "PyramidCoop", "UDP", 0)
		ok = r == UPNP.UPNP_RESULT_SUCCESS
		ext = _upnp.query_external_address()
	call_deferred("_upnp_done", ok, ext)

func _upnp_done(ok: bool, ext: String) -> void:
	if _upnp_thread:
		_upnp_thread.wait_to_finish()
		_upnp_thread = null
	upnp_ok = ok
	external_ip = ext
	upnp_finished.emit(ok, ext)

## Lokale IPv4-Adressen (LAN, VPN wie Tailscale 100.x).
func local_ips() -> Array:
	var out := []
	for ip in IP.get_local_addresses():
		if ip.count(".") == 3 and not ip.begins_with("127.") and not ip.begins_with("169.254."):
			out.append(ip)
	return out

## Beitrittscodes für alle bekannten Adressen des Hosts.
func join_codes() -> Array:
	var out := []
	if external_ip != "":
		out.append({"label": "Internet", "ip": external_ip, "code": JoinCode.encode(external_ip, port)})
	for ip in local_ips():
		var label := "VPN" if ip.begins_with("100.") or ip.begins_with("26.") else "LAN"
		out.append({"label": label, "ip": ip, "code": JoinCode.encode(ip, port)})
	return out

func _exit_tree() -> void:
	close()
