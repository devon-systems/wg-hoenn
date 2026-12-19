package main

is_int(value) if {
	is_number(value)
	floor(value) == value
}

is_ipv4(addr) if {
	is_string(addr)
	not contains(addr, ":")
	not contains(addr, "/")
	net.cidr_is_valid(concat("", [addr, "/32"]))
}

valid_ipv4_subnet(cidr) if {
	is_string(cidr)
	not contains(cidr, ":")
	net.cidr_is_valid(cidr)
	parts := split(cidr, "/")
	count(parts) == 2
	is_ipv4(parts[0])
	net.cidr_merge([cidr]) == {cidr}
}

subnet_prefix(cidr) := to_number(parts[1]) if {
	valid_ipv4_subnet(cidr)
	parts := split(cidr, "/")
}

ipv4_to_int(addr) := (((to_number(p[0]) * 16777216) + (to_number(p[1]) * 65536)) + (to_number(p[2]) * 256)) + to_number(p[3]) if {
	p := split(addr, ".")
}

subnet_reserved_ints := {network_int, broadcast_int} if {
	valid_ipv4_subnet(input.subnet)
	parts := split(input.subnet, "/")
	network_int := ipv4_to_int(parts[0])
	broadcast_int := network_int + (bits.lsh(1, 32 - to_number(parts[1])) - 1)
}

deny contains "subnet must be a canonical IPv4 CIDR" if {
	not valid_ipv4_subnet(input.subnet)
}

deny contains "subnet prefix differs from prefixLength" if {
	valid_ipv4_subnet(input.subnet)
	not is_int(input.prefixLength)
}

deny contains "subnet prefix differs from prefixLength" if {
	valid_ipv4_subnet(input.subnet)
	is_int(input.prefixLength)
	subnet_prefix(input.subnet) != input.prefixLength
}

deny contains "invalid listenPort" if {
	not valid_port(input.listenPort)
}

valid_port(port) if {
	is_int(port)
	port >= 1
	port <= 65535
}

deny contains "endpoint must be an IPv4 address with listenPort" if {
	not valid_endpoint(input.endpoint, input.listenPort)
}

valid_endpoint(endpoint, listen_port) if {
	is_string(endpoint)
	valid_port(listen_port)
	parts := split(endpoint, ":")
	count(parts) == 2
	is_ipv4(parts[0])
	parts[1] == sprintf("%d", [listen_port])
}

deny contains "hub is missing from inventory" if {
	not has_hub
}

has_hub if {
	is_string(input.hub)
	_ := input.nodes[input.hub]
}

deny contains msg if {
	some name, node in input.nodes
	not is_ipv4(node.address)
	msg := sprintf("%s: %v is not a valid IPv4 address", [name, node.address])
}

deny contains msg if {
	valid_ipv4_subnet(input.subnet)
	some name, node in input.nodes
	is_ipv4(node.address)
	not net.cidr_contains(input.subnet, node.address)
	msg := sprintf("%s: %s is outside %s", [name, node.address, input.subnet])
}

deny contains msg if {
	reserved := subnet_reserved_ints
	some name, node in input.nodes
	is_ipv4(node.address)
	net.cidr_contains(input.subnet, node.address)
	ipv4_to_int(node.address) in reserved
	msg := sprintf("%s: %s is a network or broadcast address", [name, node.address])
}
