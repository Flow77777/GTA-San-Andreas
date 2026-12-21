# Atalhos. Uso:
#   make verificar PASTA="/caminho/para/GTA San Andreas"
#   make apk       PASTA="/caminho/para/GTA San Andreas"
#   make instalar  PASTA="/caminho/para/GTA San Andreas"
#   make test
PASTA ?=

.PHONY: verificar apk instalar test

verificar:
	@test -n "$(PASTA)" || { echo 'uso: make verificar PASTA="/caminho/GTA San Andreas"'; exit 64; }
	python3 scripts/verificar-pasta-do-jogo.py "$(PASTA)"

apk:
	@test -n "$(PASTA)" || { echo 'uso: make apk PASTA="/caminho/GTA San Andreas"'; exit 64; }
	./scripts/build-apk.sh "$(PASTA)"

instalar:
	@test -n "$(PASTA)" || { echo 'uso: make instalar PASTA="/caminho/GTA San Andreas"'; exit 64; }
	./scripts/build-apk.sh "$(PASTA)" --instalar

test:
	python3 -m unittest discover -s tests -v
	bash -n scripts/build-apk.sh
