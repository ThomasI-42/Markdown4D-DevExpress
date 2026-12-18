# Markdown4D-DevExpress

Prints the VCL viewer of [Markdown4D](https://github.com/GDKsoftware/Markdown4D)
through the DevExpress ExpressPrinting System (`TdxComponentPrinter`), with its
preview, page setup, headers, footers, report title, footnotes and PDF export.

Markdown4D prints on its own with `Viewer.Print`. You need this package only
when your application already prints through DevExpress.

## Requirements

- Delphi 13 Florence. The package is also prepared for Delphi 12 Athens, but has
  not been built there yet.
- DevExpress VCL with the ExpressPrinting System, under your own license. No
  DevExpress code is part of this repository.
- Markdown4D with printing support. That is not in a release yet (2.5.0 does not
  have it); it is proposed in
  [GDKsoftware/Markdown4D#194](https://github.com/GDKsoftware/Markdown4D/pull/194).
  Until it is merged, the submodule `Lib\Markdown4D` points to the branch of that
  pull request.

```bat
git clone --recurse-submodules https://github.com/ThomasI-42/Markdown4D-DevExpress.git
```

In an existing clone, run `git submodule update --init`.

## Usage

Add `Source` and the `Source\Core`, `Source\Layout` and `Source\Vcl` folders of
Markdown4D to the search path of your project. Once the unit is part of the
application, a component printer picks the report link for any `TMarkdownViewer`:

```pascal
uses
  dxPSCore,
  Markdown4D.Vcl.DevExpress.ReportLink;

const Link = ComponentPrinter.AddLink(Viewer);
Link.ReportTitle.Text := 'Release notes';
Link.Preview;
```

Every rebuild of the report takes a new print document from the viewer, so the
report shows the text, theme and images the viewer has at that moment. Paper is
white, so a dark theme prints with the light preset. The pages are cut as
`TMarkdownPrintDocument` cuts them, with the title and the footnotes taking room
from the pages they appear on.

The report link keeps the print document in `Document` and the viewer in
`Viewer`. It frees the document when the viewer is freed or the link is pointed
at another component.

**Known limitation:** the PDF export of DevExpress converts the pages itself and
does not keep the formula font, so formulas come out misplaced there. Print to a
PDF printer to keep them.

## Package

`packages\Markdown4D.Vcl.DevExpress.dproj` is a runtime package for Win32, Win64
and Win64x. It has no design-time part: the report link registers itself when the
unit is linked into the application.

Open `Markdown4D.DevExpress.groupproj` and build `Markdown4D.Core`,
`Markdown4D.Vcl` and `Markdown4D.Vcl.DevExpress` in that order. They go to the
shared package folders of the IDE, so when you have Markdown4D installed, this
replaces its `Core` and `Vcl` packages with those of the submodule.

The package requires `dxPSCoreRS37` on Delphi 13 and `dxPSCoreRS29` on Delphi 12,
and picks it with `{$IFDEF VER360}` in its `requires` clause.
`{$IF CompilerVersion ...}` does not work there: the constant is not declared yet
while the compiler reads that clause. The IDE rewrites the clause when you change
the package there, so check afterwards that the condition is still in place.

## Building and testing

```bat
build.bat
```

This builds and runs the DUnitX suite on Win32 and Win64x, and builds the packages
for all three platforms. It writes the packages to `build\` and leaves those
installed in the IDE alone. The script takes the newest installed Delphi; set
`MARKDOWN4D_STUDIO` to a version number such as `37.0` to force one.

The compiler finds DevExpress through the library path that its installer sets up.

## License

[MIT](LICENSE). This is an independent project, not affiliated with GDK Software
or Developer Express Inc.
