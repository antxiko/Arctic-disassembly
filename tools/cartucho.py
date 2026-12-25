"""Lo que la maquinaria (tools/bancos.py) necesita saber de ESTE cartucho, medido en los bytes de la ROM.

MegaROM de 128 KB, 8 bancos de 16 KB. El banco 0 esta fijo en la ventana 0x4000; un solo registro, 0x7000, elige el de la
ventana 0x8000. Cada banco es un modulo con el org de la ventana donde se ejecuta o se lee.
"""
TAM = 0x4000
BANCOS = list(range(8))
ORG = {0: 0x4000, 1: 0x8000, 2: 0x8000, 3: 0x8000, 4: 0x8000, 5: 0x8000, 6: 0x8000, 7: 0x8000}


def nombre(b):
    return "b%02X" % b


# Modulos: nombre -> (desplazamiento en la ROM, bytes, org)
MODULOS = {nombre(b): (b * TAM, TAM, ORG[b]) for b in BANCOS}
ORDEN = [nombre(b) for b in BANCOS]
REGISTRO = {0x7000: 0x8000}

# El banco que hay en una ventana si la rutina que salta no lo pone ella: modulo -> {ventana: banco}.
CASA = {"b00": {0x8000: 1}}

# (modulo, pc de la llamada) -> banco, donde la busqueda hacia atras no vale.
BANCO_A_MANO = {}

# Rutinas que ponen un banco y vuelven con el puesto: (modulo, destino) -> {ventana: banco}
PONEN = {}

# Tablas de saltos: (modulo, tabla, entradas)
TABLAS = [
    ("b01", 0x9F49, 16),   # b01:9F48, segun la direccion de la bola, (ix+3)
]

DESPACHA = {}

# Rutinas de texto: modulo -> {rutina: bytes de cabecera}. Detras del call van la cabecera y un texto hasta un 0xFF.
CADENAS = {}

CIEGOS_SIN_DESTINO = {}


if __name__ == "__main__":
    import sys
    if len(sys.argv) == 3 and sys.argv[1] == "org":
        print("%#06x" % MODULOS["b" + sys.argv[2].upper()][2])
