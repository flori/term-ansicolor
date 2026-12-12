require 'tins/xt/full'
require 'tins/xt/ask_and_send'

# Top-level namespace for the ANSI terminal-coloring library.
# All public entry points live under `Term::ANSIColor`.
module Term

  # Provides a set of methods for coloring terminal output with ANSI escape
  # sequences, as well as cursor-movement, private-mode, and hyperlink
  # helpers. The module can be mixed into your own classes or extended into
  # `String` for inline use.
  #
  # @example Coloring a string
  #   Term::ANSIColor.color(:green) { "hello" } # => "\e[32mhello\e[0m"
  module ANSIColor
    require 'term/ansicolor/version'
    require 'term/ansicolor/attribute'
    require 'term/ansicolor/rgb_triple'
    require 'term/ansicolor/hsl_triple'
    require 'term/ansicolor/ppm_reader'
    require 'term/ansicolor/attribute/text'
    require 'term/ansicolor/attribute/color8'
    require 'term/ansicolor/attribute/intense_color8'
    require 'term/ansicolor/attribute/color256'
    require 'term/ansicolor/movement'
    include Term::ANSIColor::Movement
    include Term::ANSIColor::TerminalModes
    require 'term/ansicolor/hyperlink'
    include Term::ANSIColor::Hyperlink
    include Term::ANSIColor::Attribute::Underline

    # Returns true, if the coloring function of this module is switched on,
    # false otherwise.
    #
    # @return [Boolean] true if coloring is enabled
    def self.coloring?
      @coloring
    end

    # Turns the coloring on or off globally, so you can easily do
    # this for example:
    #   Term::ANSIColor::coloring = STDOUT.isatty
    #
    # @param val [Object] truthy to enable coloring, falsy to disable it
    # @return [Boolean] the new coloring state
    def self.coloring=(val)
      @coloring = !!val
    end
    self.coloring = true

    # Returns true, if the true-coloring mode of this module is switched on,
    # false otherwise.
    #
    # @return [Boolean] true if 24-bit true-color mode is enabled
    def self.true_coloring?
      @true_coloring
    end

    # Turns the true-coloring mode on or off globally. When enabled, 24-bit
    # colors are emitted if the terminal supports them:
    #   Term::ANSIColor::true_coloring = ENV['COLORTERM'] =~ /\A(truecolor|24bit)\z/
    #
    # @param val [Object] truthy to enable true-coloring, falsy to disable
    # @return [Boolean] the new true-coloring state
    def self.true_coloring=(val)
      @true_coloring = !!val
    end
    self.true_coloring = false

    # Regular expression that is used to scan for ANSI-Attributes while
    # uncoloring strings.
    COLORED_REGEXP = /\e\[(?:(?:[349]|10)[0-7]|[0-9]|[34]8;(5;\d{1,3}|2;\d{1,3}(;\d{1,3}){2})|4:\d|53)?m/

    # Returns an uncolored version of the string, i.e. all ANSI attributes
    # are stripped.
    #
    # @overload uncolor(string)
    #   @param string [String] the string to strip of ANSI attributes
    #   @return [String] the uncolored string
    #
    # @overload uncolor
    #   @yield the value whose string form is stripped of ANSI attributes
    #   @return [String] the uncolored string
    #
    # @note The result is extended with `Term::ANSIColor` so it can be
    #   re-colored.
    def uncolor(string = nil) # :yields:
      if block_given?
        yield.to_str.gsub(COLORED_REGEXP, '')
      elsif string.respond_to?(:to_str)
        string.to_str.gsub(COLORED_REGEXP, '')
      elsif respond_to?(:to_str)
        to_str.gsub(COLORED_REGEXP, '')
      else
        ''.dup
      end.extend(Term::ANSIColor)
    end

    alias uncolored uncolor

    # Applies a raw ANSI SGR code (+code+) to +string+ or the block's return
    # value, wrapping it in `\e[<code> m ... \e[0m`. If neither a string nor
    # a block is given, only the "switch on" sequence is returned.
    #
    # @param code [String, Integer] the SGR parameter sequence (e.g. `"31"`,
    #   `"38;2;255;0;0"`)
    # @param string [String, nil] optional text to color
    # @yield optional value whose string form is colored
    # @return [String] the wrapped, colored string
    def apply_code(code, string = nil, &block)
      result = ''.dup
      result << "\e[#{code}m" if Term::ANSIColor.coloring?
      if block_given?
        result << yield.to_s
      elsif string.respond_to?(:to_str)
        result << string.to_str
      elsif respond_to?(:to_str)
        result << to_str
      else
        return result # only switch on
      end
      result << "\e[0m" if Term::ANSIColor.coloring?
      result.extend(Term::ANSIColor)
    end

    # Applies the named attribute (e.g. `:red`, `:bold`) to +string+ or the
    # block's return value. Resolves the attribute via `Attribute.[]` and
    # delegates to #apply_code.
    #
    # @param name [Symbol, String] the attribute name
    # @param string [String, nil] optional text to color
    # @yield optional value whose string form is colored
    # @raise [ArgumentError] if the attribute is unknown
    # @return [String] the wrapped, colored string
    def apply_attribute(name, string = nil, &block)
      attribute = Attribute[name] or
        raise ArgumentError, "unknown attribute #{name.inspect}"
      apply_code(attribute.code, string, &block)
    end

    # Returns +string+ or the block's result colored with +name+. If neither
    # a string nor a block is given, only the "switch on" escape sequence for
    # +name+ is returned.
    #
    # @param name [Symbol, String] the foreground color or text attribute
    # @param string [String, nil] optional text to color
    # @yield optional value whose string form is colored
    # @raise [ArgumentError] if the attribute is unknown
    # @return [String] the colored string
    def color(name, string = nil, &block)
      apply_attribute(name, string, &block)
    end

    # Returns +string+ or the block's result with a background colored with
    # +name+. If neither a string nor a block is given, only the "switch on"
    # escape sequence for the background +name+ is returned.
    #
    # @param name [Symbol, String] the background color
    # @param string [String, nil] optional text to set the background on
    # @yield optional value whose string form is colored
    # @raise [ArgumentError] if the attribute is unknown
    # @return [String] the background-colored string
    def on_color(name, string = nil, &block)
      attribute = Attribute[name] or
        raise ArgumentError, "unknown attribute #{name.inspect}"
      attribute = attribute.dup
      attribute.background = true
      apply_attribute(attribute, string, &block)
    end

    class << self
      # Returns an array of all `Term::ANSIColor` attribute names as
      # symbols.
      #
      # @return [Array<Symbol>] all registered attribute names
      def term_ansicolor_attributes
        ::Term::ANSIColor::Attribute.attributes.map(&:name)
      end

      alias attributes term_ansicolor_attributes
    end

    # Returns an array of all `Term::ANSIColor` attribute names as
    # symbols. Instance-level counterpart of the singleton method.
    #
    # @return [Array<Symbol>] all registered attribute names
    def  term_ansicolor_attributes
      ::Term::ANSIColor.term_ansicolor_attributes
    end

    alias attributes term_ansicolor_attributes

    extend self
  end
end
