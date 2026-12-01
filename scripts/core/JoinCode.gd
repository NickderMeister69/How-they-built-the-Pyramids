class_name JoinCode
## Kodiert IPv4-Adresse + Port als kurzen Beitrittscode (z. B. "K7Q2M-4XH9P").
## Alphabet ohne verwechselbare Zeichen (0/O, 1/I/L).

const ALPHABET := "23456789ABCDEFGHJKMNPQRSTUVWXYZ"  # 31 Zeichen
const LEN := 10

static func encode(ip: String, port: int) -> String:
	var parts := ip.split(".")
	if parts.size() != 4:
		return ""
	var n := 0
	for p in parts:
		n = (n << 8) | (int(p) & 255)
	n = (n << 16) | (port & 65535)
	var s := ""
	for i in LEN:
		s = ALPHABET[n % 31] + s
		n /= 31
	return s.substr(0, 5) + "-" + s.substr(5)

## Gibt {"ip": String, "port": int} zurück oder ein leeres Dictionary.
## Akzeptiert auch "ip:port" oder eine reine IP.
static func decode(code: String) -> Dictionary:
	var c := code.strip_edges().to_upper().replace("-", "").replace(" ", "")
	if c.count(".") == 3:
		var hostport := code.strip_edges().split(":")
		var port := Net.DEFAULT_PORT if hostport.size() < 2 else int(hostport[1])
		return {"ip": hostport[0], "port": port}
	if c.length() != LEN:
		return {}
	var n := 0
	for ch in c:
		var v := ALPHABET.find(ch)
		if v < 0:
			return {}
		n = n * 31 + v
	var port := n & 65535
	n >>= 16
	var ip := "%d.%d.%d.%d" % [(n >> 24) & 255, (n >> 16) & 255, (n >> 8) & 255, n & 255]
	return {"ip": ip, "port": port}
