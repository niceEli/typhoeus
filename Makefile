HOST ?= $(shell hostname)

DETERMINATE_OPTS = \
	--option extra-substituters https://install.determinate.systems \
	--option extra-trusted-public-keys cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM=

switch:
	nh os switch . -H $(HOST)
boot:
	nh os boot . -H $(HOST)
update:
	nh os switch . -H $(HOST) -u
update-boot:
	nh os boot . -H $(HOST) -u

bootstrap:
	sudo nixos-rebuild switch --flake .#$(HOST) $(DETERMINATE_OPTS)

HOME_CFG ?= $(shell hostname -s)
home-switch:
	nh home switch . -c $(HOME_CFG)
home-bootstrap:
	nix run home-manager/master -- switch --flake .#$(HOME_CFG)

determinate-install:
	curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install

.PHONY: switch boot update update-boot bootstrap home-switch home-bootstrap determinate-install
