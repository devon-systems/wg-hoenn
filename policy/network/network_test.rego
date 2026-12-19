package main

valid_network := {
	"prefixLength": 24,
	"listenPort": 51821,
	"subnet": "10.254.1.0/24",
	"domain": "hoenn",
	"hub": "sunnyshore",
	"endpoint": "40.160.83.152:51821",
	"nodes": {
		"sunnyshore": {"address": "10.254.1.1"},
		"mauville": {"address": "10.254.1.2"},
	},
}

test_valid_network_passes if {
	count(deny) == 0 with input as valid_network
}

test_host_bits_in_subnet_denied if {
	msgs := deny with input as object.union(valid_network, {"subnet": "10.254.1.5/24"})
	"subnet must be a canonical IPv4 CIDR" in msgs
}

test_prefix_length_mismatch_denied if {
	msgs := deny with input as object.union(valid_network, {"prefixLength": 25})
	msgs == {"subnet prefix differs from prefixLength"}
}

test_invalid_listen_port_denied if {
	msgs := deny with input as object.union(valid_network, {"listenPort": 70000})
	"invalid listenPort" in msgs
}

test_endpoint_port_mismatch_denied if {
	msgs := deny with input as object.union(valid_network, {"endpoint": "40.160.83.152:51822"})
	msgs == {"endpoint must be an IPv4 address with listenPort"}
}

test_non_ipv4_endpoint_denied if {
	msgs := deny with input as object.union(valid_network, {"endpoint": "hub.example.com:51821"})
	msgs == {"endpoint must be an IPv4 address with listenPort"}
}

test_missing_hub_denied if {
	msgs := deny with input as object.union(valid_network, {"hub": "slateport"})
	msgs == {"hub is missing from inventory"}
}

test_address_outside_subnet_denied if {
	msgs := deny with input as object.union(valid_network, {
		"nodes": object.union(valid_network.nodes, {"mauville": {"address": "10.254.2.2"}}),
	})
	msgs == {"mauville: 10.254.2.2 is outside 10.254.1.0/24"}
}

test_network_and_broadcast_addresses_denied if {
	msgs := deny with input as object.union(valid_network, {
		"nodes": {
			"sunnyshore": {"address": "10.254.1.0"},
			"mauville": {"address": "10.254.1.255"},
		},
	})
	msgs == {
		"sunnyshore: 10.254.1.0 is a network or broadcast address",
		"mauville: 10.254.1.255 is a network or broadcast address",
	}
}

test_non_octet_boundary_subnet_bounds if {
	msgs := deny with input as object.union(valid_network, {
		"prefixLength": 22,
		"subnet": "10.254.0.0/22",
		"nodes": {
			"sunnyshore": {"address": "10.254.0.0"},
			"mauville": {"address": "10.254.1.255"},
			"lavaridge": {"address": "10.254.3.255"},
		},
	})
	msgs == {
		"sunnyshore: 10.254.0.0 is a network or broadcast address",
		"lavaridge: 10.254.3.255 is a network or broadcast address",
	}
}
