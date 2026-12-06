HOST ?= $(shell hostname)

switch:
	nh os switch . -H $(HOST)
boot:
	nh os boot . -H $(HOST)
update:
	nh os switch . -H $(HOST) -u
update-boot:
	nh os boot . -H $(HOST) -u

bootstrap:
	sudo nixos-rebuild switch --flake .#$(HOST)

HOME_CFG ?= $(shell hostname -s)
home-switch:
	nh home switch . -c $(HOME_CFG)
home-bootstrap:
	nix run home-manager/master -- switch --flake .#$(HOME_CFG)

.PHONY: switch boot update update-boot bootstrap home-switch home-bootstrap
