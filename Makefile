# Arctic (Artdink, Pony Canyon, MSX2) - desensamblado
#
# El orden de las cosas: trazar el flujo -> generar el listado -> comprobar que vuelve a dar la ROM byte a byte ->
# las comprobaciones que el reensamblado NO cubre.
#
# MegaROM de 128 KB, 8 bancos de 16 KB. Cada banco es un modulo (b00..b07) con el org de la ventana en la que corre
# o se lee (tools/cartucho.py), su trazado, sus notas y su listado.
#
# La ROM no se distribuye. Hace falta en la raiz como arctic.rom, y `make comprueba` verifica el sha256.

ROM      = arctic.rom
SHA      = 3dcb85704006e2a3d95f11e9e2dbf13f1457b55f89727d70940ed7720ea0c78c
SRC      = src
WORK     = work
TITULO   = Arctic - Artdink, Pony Canyon - MSX2 - MegaROM de 128 KB (bancos de 16 KB)
BANCOS   = 00 01 02 03 04 05 06 07

all: listado verify sanity test

$(ROM):
	@echo "=================================================================="
	@echo " Falta $(ROM), y este repositorio NO lo distribuye."
	@echo ""
	@echo " Es Arctic (Artdink, Pony Canyon) para MSX2, 131072 bytes exactos."
	@echo " Ponlo aqui con ese nombre. Para comprobar que es el mismo:"
	@echo "     sha256sum $(ROM)"
	@echo "     $(SHA)"
	@echo "=================================================================="
	@false

comprueba: $(ROM)
	@echo "$(SHA)  $(ROM)" | sha256sum -c -

$(WORK)/b00.bin: $(ROM)
	@mkdir -p $(WORK)
	python3 -c "d=open('$(ROM)','rb').read(); [open('$(WORK)/b%02X.bin'%b,'wb').write(d[b*0x4000:(b+1)*0x4000]) for b in range(8)]"

# El trazado de los ocho bancos (y las llamadas que cruzan el mapper).
trace: $(WORK)/b00.bin
	python3 tools/bancos.py

listado: trace
	@for b in $(BANCOS); do \
	  python3 tools/mkasm.py $(WORK)/b$$b.bin `python3 tools/cartucho.py org $$b` \
	        $(WORK)/b$$b.trace.json $(SRC)/b$$b.notes $(WORK)/msx.sym $(SRC)/arctic_b$$b.asm \
	        "$(TITULO) - banco $$b" || exit 1; \
	done

# La prueba que decide si el desensamblado es fiable: cada banco reensambla a sus 16384 bytes, y los ocho
# dan el fichero entero.
verify: $(WORK)/b00.bin
	@for b in $(BANCOS); do \
	  sh tools/verify_build.sh $(SRC)/arctic_b$$b.asm $(WORK)/b$$b.bin \
	     `python3 tools/cartucho.py org $$b` $(WORK)/b$$b.out.bin || exit 1; \
	done
	@cat $(foreach b,$(BANCOS),$(WORK)/b$(b).out.bin) > $(WORK)/reensamblada.rom
	@echo "$(SHA)  $(WORK)/reensamblada.rom" | sha256sum -c -

# Lo que el reensamblado NO puede cazar: que el trazado se haya quedado viejo frente a lo declarado
# (src/bNN.entries, tools/cartucho.py), y que quede algun byte sin explicar.
sanity: $(WORK)/b00.bin
	@python3 tools/bancos.py > $(WORK)/bancos.txt
	@cat $(WORK)/bancos.txt
	@echo "== ni un byte sin explicar =="
	@python3 tools/presupuesto.py > $(WORK)/presupuesto.txt; r=$$?; tail -1 $(WORK)/presupuesto.txt; exit $$r

densidad:
	@for b in $(BANCOS); do \
	  echo "-- b$$b"; python3 tools/densidad.py $(SRC)/arctic_b$$b.asm | tail -2; \
	done

test:
	@echo "=================================================================="
	@echo " Tests"
	@echo "=================================================================="
	@python3 -m unittest discover -s tests -v

# Imagenes, GIF y sonidos: necesitan PIL, numpy y lameenc (el python de Programs).
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
imagenes: $(ROM)
	$(PYIMG) tools/imagenes.py work/web

gif: $(ROM)
	$(PYIMG) tools/escenas.py work/web

musica: $(ROM)
	$(PYIMG) tools/sonidos.py work/web

.PHONY: all comprueba trace listado verify sanity densidad test clean imagenes gif musica

clean:
	rm -f $(WORK)/b*.trace.json $(WORK)/b*.blocks $(WORK)/b*.out.bin $(WORK)/reensamblada.rom

# La web: docs/ con Jekyll.
JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
