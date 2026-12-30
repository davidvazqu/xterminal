xterminal

A native terminal for macOS, written in Swift with AppKit and SwiftTerm. It ships with a futuristic blue theme by default, though you can change it to whatever you like.

What you get

Runs your shell (usually zsh) as a login session
16-color blue palette and a transparent background
Multiple windows, each with its own shell
Auto-scroll while you select text
What you need

macOS 13 or later
Apple Command Line Tools (xcode-select --install) or Xcode
Swift 5.9 or later
An internet connection the first time you build (SwiftPM downloads SwiftTerm; after that it's cached)
Installation

From the project folder:

bash
bash build.sh
The script builds the project, creates xterminal.app, and opens it. If you like it and want to keep it around:

bash
cp -R xterminal.app /Applications/
Shortcuts

Shortcut	Action
Cmd+N	New window
Cmd+W	Close window
Cmd+C	Copy
Cmd+V	Paste
Cmd+A	Select all
Cmd+Q	Quit
Customization

Everything lives in Sources/xterminal/main.swift:

What to change	Where
Colors	fondo, texto, cursor, seleccion, and paleta
Transparency	withAlphaComponent(0.75) (1.0 is solid)
Font size	ofSize: 14
Selection auto-scroll speed	lines: 4 in activarAutoScroll()
After changing anything, close the app and run bash build.sh again.

Structure

text
xterminal/
├── Package.swift
├── build.sh
├── README.md
└── Sources/xterminal/main.swift
Credits

Terminal emulation is provided by SwiftTerm, by Miguel de Icaza.