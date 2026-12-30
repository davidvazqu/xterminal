xterminal

Terminal nativa para macOS, escrita en Swift con AppKit y SwiftTerm, con un tema azul futurista.

Características
Ejecuta tu shell (normalmente zsh) como sesión de inicio
Paleta azul de 16 colores y fondo transparente
Varias ventanas, cada una con su propio shell
Desplazamiento automático al seleccionar texto más allá del borde
Requisitos
macOS 13 o posterior
Command Line Tools de Apple (xcode-select --install) o Xcode
Swift 5.9 o posterior
Conexión a internet en la primera compilación
Instalación

Desde la carpeta del proyecto:

bash
bash build.sh

El script compila el proyecto, crea MiTerminal.app y lo abre. Para instalarlo:

bash
cp -R MiTerminal.app /Applications/
Atajos
Atajo	Acción
Cmd+N	Nueva ventana
Cmd+W	Cerrar ventana
Cmd+C	Copiar
Cmd+V	Pegar
Cmd+A	Seleccionar todo
Cmd+Q	Salir
Personalización

Todo está en Sources/MiTerminal/main.swift:

Qué cambiar	Dónde
Colores	fondo, texto, cursor, seleccion y paleta
Transparencia	withAlphaComponent(0.75) (1.0 es sólido)
Tamaño de letra	ofSize: 14
Velocidad de selección	lines: 4 en activarAutoScroll()

Después de cambiar algo, cierra la app y vuelve a ejecutar bash build.sh.

Estructura
MiTerminal/
├── Package.swift
├── build.sh
├── README.md
└── Sources/MiTerminal/main.swift
Créditos

La emulación de terminal es de SwiftTerm, de Miguel de Icaza.
