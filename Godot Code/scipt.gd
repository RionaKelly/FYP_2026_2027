extends Node

var serial: GdSerial

func _ready():
	serial = GdSerial.new()
	
	# List available ports
	var ports: Dictionary = serial.list_ports()
	for i in ports:
		var info = ports[i]
		print("- ", info["port_name"], " (", info["device_name"], ")")
	
	serial.set_port("COM3") # ("COM3") for Windows, ("/dev/ttyACM0") for Linux
	serial.set_baud_rate(115200)
	
	var response = ""
	
	if serial.open():
		print("Serial Open")
		serial.writeline("Hello")
		await get_tree().create_timer(2.0).timeout
		while serial.bytes_available() > 0:
			response = serial.readline()
			if response.substr(0, 8) == "TO_GODOT":
				print("Response: ", response.substr(8))
		serial.writeline("0")
		serial.close()
		print("Serial Close")

# SECURITY_NOTES
# 1. The only information transferred both ways are:
# 	a) The initial connection trigger and check to make sure both devices are connected.
# 	b) The save data once connection is confirmed
# 2. Info will be encrypted so data will not be readable
# 3. Data will be checked and verified to make sure everything makes sense so modified info will not pass to the app
# 4. The only thing save data will be used for is variables so no malicious code can be injected
