

def "nu-complete kdeconnect-cli backends" [] {
	^kdeconnect-cli --list-backends
	| parse "{name}|{state}"
	| each {|provider|
		{
			value: $provider.name
			description: $provider.state
			style: {fg: (if $provider.state == "enabled" { "green" } else { "red" })}
		}
	}
}


def "nu-complete kdeconnect-cli names" [] {
	^kdeconnect-cli --list-devices
}

def "nu-complete kdeconnect-cli devices" [] {
	^kdeconnect-cli --list-devices
}

def "nu-complete kdeconnect-cli remote-commands" [] {
	# TODO: analyse the command line to detect which device has been specified
	# TODO: nushell should expose a proper api for this kind of introspection
	let buf = commandline
	let tokens = $buf | split row " "
	^kdeconnect-cli --list-commands
}

# Based on `kdeconnect-cli --version` == 25.04.2
export extern kdeconnect-cli [
	--list-devices (-l) # List all devices
	--list-available (-a) # List available (paired and reachable) devices
	--list-backends (-b) # List all backends and status
	--enable-backend: string@"nu-complete kdeconnect-cli backends" # Enable the specified backend
	--disable-backend: string@"nu-complete kdeconnect-cli backends" # Disable the specified backend
	--id-only # Make --list-devices or --list-available print only the devices id, to ease scripting
	--name-only # Make --list-devices or --list-available print only the devices name, to ease scripting
	--id-name-only # Make --list-devices or --list-available print only the devices id and name, to ease scripting
    --refresh # Search for devices in the network and re-establish connections
	--pair #                        Request pairing to a said device
	--ring #                        Find the said device by ringing it.
	--unpair #                      Stop pairing to a said device
	--ping #                        Sends a ping to said device
	--ping-msg: string # Same as ping but you can set the message to display
	--send-clipboard #              Sends the current clipboard to said device
	--share: string #         Share a file/URL to a said device
	--share-text: string #           Share text to a said device
	--list-notifications #          Display the notifications on a said device
	--lock #                        Lock the specified device
	--unlock #                      Unlock the specified device
	--send-sms: string #          Sends an SMS. Requires destination
	--destination: string #  Phone number to send the message
	--attachment: string #      File urls to send attachments with the message (can be passed multiple times)
  # --device, -d <dev>            Device ID
  # --name, -n <name>             Device Name
    --encryption-info #             Get encryption info about said device
    --list-commands #               Lists remote commands and their ids
  # --execute-command <id>        Executes a remote command by id
	--send-keys (-k): string #         Sends keys to a said device
	--my-id #                       Display this device's id and exit
	--help (-h) #                    Displays help on commandline options.
	--help-all #                    Displays help, including generic Qt options.
	--version (-v) #                 Displays version information.
	--author #                      Show author information.
	--license #                     Show license information.
	--desktopfile: string #     The base file name of the desktop entry for this application.
]
