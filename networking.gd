extends Node
signal received_user_id
signal received_anchor_uuid
# By default, these expressions are interchangeable.
var PORT = 8081

# this will be overwritten by the config parsing
var IP_ADDRESS="localhost"

var MAX_CLIENTS = 2
var peer
var num_peers = 0
func _ready() -> void:
	var arg = OS.get_cmdline_user_args()[0] # try to see if we started up with the word "server"
	print("arg is" , arg)
	var file = FileAccess.open("config.json", FileAccess.READ)
	var content = file.get_as_text()
	var config = JSON.parse_string(content)
	print(config)
	IP_ADDRESS = config["ip_address"]
	PORT= int(config["port"])
	if arg == "server":
		print("I am a server")
		# Create server.
		peer = ENetMultiplayerPeer.new()
		peer.create_server(PORT, MAX_CLIENTS)
		multiplayer.multiplayer_peer = peer
		multiplayer.peer_connected.connect(server_handle_peer_connect)
		return		

	print("I am a client")
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(IP_ADDRESS, PORT)
	multiplayer.multiplayer_peer = peer
	multiplayer.connected_to_server.connect(client_connected_to_server)
	multiplayer.connection_failed.connect(con_failed)
	multiplayer.server_disconnected.connect(server_lost)
	multiplayer.peer_connected.connect(client_handle_peer_connect)
	
func client_handle_peer_connect(id):
	num_peers+=1
	
func server_lost():
	print("server lost")
func con_failed():
	print("failed to connect to server")
func client_connected_to_server():
	print("client made contact with server")
	# start a timeout that will then make an rpc call
	await get_tree().create_timer(2).timeout
	send_user_id.rpc("client triggered rtc call")
	
func server_handle_peer_connect(id):
	print("server was contacted by peer id",id)
	
# the goal will be to have function that a peer can start to signal to the server that the other peer needs some information
@rpc("any_peer","call_remote","reliable",0)
func send_user_id(message):
	var sender_id = multiplayer.get_remote_sender_id()
	# ensure it's not our own id, and that we aren't server, well I suppose since we called remote it wont be
	if multiplayer.is_server():
		print("server responding")
		print("round trip complete")
		print("their message was","-- %s --" %message)
		pass
	else:
		pass
