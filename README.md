# Term::ANSIColor - ANSI escape sequences in Ruby

## Description

A Ruby library that colors and decorates strings using ANSI escape
sequences. It also provides cursor-movement, screen-erasure, and terminal
private-mode helpers for building simple terminal UIs without pulling in a
full TUI framework.

## Documentation

Complete API documentation is available at:
[GitHub.io](https://flori.github.io/term-ansicolor/)

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'term-ansicolor'
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install term-ansicolor

## Usage

```ruby
require 'term/ansicolor'
include Term::ANSIColor
```

## Some Usage Examples

### Basic Coloring

Every style and color is available as a constant, a unary method, or a
block form. All three are equivalent:

```ruby
print red, "bold", reset, "\n"        # constants
print red("bold"), "\n"               # unary argument
print red { "bold" }, "\n"            # block
```

Foreground and background combine freely, including via nesting:

```ruby
print on_red { green("green on red") }, "\n"
```

### Text Styles

Beyond the 16 base colors there are text-style modifiers:

```ruby
print bold("bold"), "\n"
print underline("plain underline"), "\n"
print underline(type: :dotted, color: "#ff0000") { "styled" }, "\n"
```

The `underline` method accepts a line `type` (`:default`, `:double`,
`:curly`, `:dotted`, `:dashed`) and an optional `color`.

### True Color and Gradients

When your terminal supports 24-bit color you can use arbitrary RGB values
and interpolate between them:

```ruby
# Auto-enable 24-bit color when the terminal advertises it:
Term::ANSIColor.true_coloring = ENV['COLORTERM'] =~ /\A(truecolor|24bit)\z/

print Attribute["#f0a050", true_coloring: true].apply("orange is best"), "\n"

text   = "Hello, world!"
gradient = Attribute["#00ff00"].gradient_to(
  Attribute["#ff8800"],
  steps: text.length,
  true_coloring: true
)
print gradient.zip(text.chars).map { |c, ch| c.apply { ch } }.join, "\n"
```

### Half-Block Terminal Graphics

The upper-half-block character `▀` holds two pixels in one cell: the top
pixel as foreground, the bottom as background. This doubles vertical
resolution for image rendering without a TUI framework:

```ruby
# Pack two pixels (top, bottom) into a single half-block cell:
print color([255, 127, 0]) { on_color([255, 63, 0]) { ?▀ } }
```

### Hyperlinks

```ruby
url = "https://github.com/flori/term-ansicolor"
print "Read the ".bold + hyperlink("Source", url) + "!\n"
```

### Cursor Movement and Terminal Modes

The library also emits raw CSI sequences for positioning and screen control:

```ruby
print move_to(1, 1)          # cursor to row 1, column 1
print clear_screen           # erase the whole display
print hide_cursor            # DECTCEM: hide the cursor
print enter_alternate_screen # switch to the alternate buffer
print start_sync_output      # begin an atomic render region
```

### Decolorizing

Strip ANSI escapes from already-colored text:

```ruby
plain = uncolored(red("colored"))
```

## Executables

The following executables are provided with Term::ANSIColor:

* `term_cdiff`: colors a diff patch
* `term_colortab`: displays a table of the 256 terminal colors with their
  indices and nearest HTML equivalents
* `term_display`: displays a ppm3 or ppm6 image file in the terminal. If the
  netpbm programs are installed it can handle a lot of other image formats
* `term_decolor`: decolors any text file that was colored with ANSI escapes
* `term_mandel`: displays the Mandelbrot set in the terminal
* `term_plasma`: draws a plasma effect on the console, optionally animated
  and refreshed every `-n seconds`
* `term_snow`: displays falling snow in the terminal using ANSI movement
  sequences

Additionally the file `examples/example.rb` in the source/gem-distribution
shows how this library can be used.

## Author

[Florian Frank](mailto:flori@ping.de)

## License

[Apache 2.0 License](./LICENSE)
