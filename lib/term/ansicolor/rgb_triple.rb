require 'term/ansicolor/rgb_color_metrics'

module Term
  module ANSIColor
    # Represents an RGB color as three 0–255 channel values.
    #
    # Supports conversion from HTML hex, CSS `rgb()` / `hsl()` strings,
    # arrays, and hashes. Provides color-distance metrics, gradient
    # generation, and transparent delegation to #to_hsl_triple for HSL
    # manipulation methods.
    class RGBTriple
      include Term::ANSIColor::RGBColorMetricsHelpers::WeightedEuclideanDistance

      # Converts and validates a single color channel value.
      #
      # @param color [Integer, String] the raw channel value
      # @param max [Integer] the maximum allowed value (default: 255)
      # @return [Integer] the validated channel value
      # @raise [ArgumentError] if the value is nil or out of range
      # @api private
      def self.convert_value(color, max: 255)
        color.nil? and raise ArgumentError, "missing color value"
        color = Integer(color)
        (0..max) === color or raise ArgumentError,
          "color value #{color.inspect} not between 0 and #{max}"
        color
      end

      private_class_method :convert_value

      # Creates an RGBTriple from an HTML hex color string.
      #
      # @param html [String] a hex color like `'#ff8800'` or `'#f80'`
      # @return [RGBTriple, nil] a new instance, or `nil` if the string
      #   does not match
      def self.from_html(html)
        case html
        when /\A#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})\z/i
          new(*$~.captures.map { |c| convert_value(c.to_i(16)) })
        when /\A#([0-9a-f])([0-9a-f])([0-9a-f])\z/i
          new(*$~.captures.map { |c| convert_value((c + c).to_i(16)) })
        end
      end

      # Creates an RGBTriple from a CSS `rgb()` color string.
      #
      # @param css [String] a CSS color like `'rgb(255, 136, 0)'` or
      #   `'rgb(100%, 53%, 0%)'`
      # @return [RGBTriple, nil] a new instance, or `nil` if the string
      #   does not match
      def self.from_css(css)
        case css
        when /\A\s*rgb\(\s*([^%\s]+)\s*%\s*,\s*([^%\s]+)\s*%\s*,\s*([^%\s]+)\s*%\s*\)\z/
          new(*$~.captures.map { |c| convert_value(((Float(c) / 100) * 0xff).round) })
        when /\A\s*rgb\(\s*([^,\s]+)\s*,\s*([^,\s]+)\s*,\s*([^\)\s]+)\s*\)\z/
          new(*$~.captures.map { |c| convert_value((Float(c)).round) })
        end
      end

      # Creates an RGBTriple from a hash with `:red`, `:green`, `:blue`
      # keys.
      #
      # @param options [Hash] channel values keyed by `:red`, `:green`,
      #   `:blue`
      # @return [RGBTriple] a new instance
      def self.from_hash(options)
        new(
          convert_value(options[:red]),
          convert_value(options[:green]),
          convert_value(options[:blue])
        )
      end

      # Creates an RGBTriple from a 3-element array of channel values.
      #
      # @param array [Array<Integer>] `[red, green, blue]` values 0–255
      # @return [RGBTriple] a new instance
      def self.from_array(array)
        new(*array)
      end

      # Converts various types into an RGBTriple.
      #
      # @param thing [#to_rgb_triple, #to_ary, #to_str, #to_hash] the
      #   value to convert; objects responding to `to_rgb_triple` are
      #   used directly, strings are tried as HTML hex, CSS `rgb()`, or
      #   CSS `hsl()`
      # @return [RGBTriple] the converted instance
      # @raise [ArgumentError] if the value cannot be converted
      def self.[](thing)
        case
        when thing.respond_to?(:to_rgb_triple) then thing.to_rgb_triple
        when thing.respond_to?(:to_ary)        then from_array(thing.to_ary)
        when thing.respond_to?(:to_str)
          thing = thing.to_str
          from_html(thing.sub(/\Aon_/, '')) || from_css(thing) ||
            Term::ANSIColor::HSLTriple.from_css(thing).full?(:to_rgb_triple)
        when thing.respond_to?(:to_hash)       then from_hash(thing.to_hash)
        else raise ArgumentError, "cannot convert #{thing.inspect} into #{self}"
        end
      end

      # Creates a new RGBTriple. All values are clamped to 0–255.
      #
      # @param red [Integer] the red channel, 0–255
      # @param green [Integer] the green channel, 0–255
      # @param blue [Integer] the blue channel, 0–255
      def initialize(red, green, blue)
        @values = [
          red.clamp(0, 0xff),
          green.clamp(0, 0xff),
          blue.clamp(0, 0xff),
        ]
      end

      # Returns the red channel value.
      #
      # @return [Integer] 0–255
      def red
        @values[0]
      end

      # Returns the green channel value.
      #
      # @return [Integer] 0–255
      def green
        @values[1]
      end

      # Returns the blue channel value.
      #
      # @return [Integer] 0–255
      def blue
        @values[2]
      end

      # Returns the channel values as percentages (0.0–100.0).
      #
      # @return [Array<Float>] `[red%, green%, blue%]`
      def percentages
        @percentages ||= @values.map { |v| 100 * v / 255.0 }
      end

      # Returns the red channel as a percentage.
      #
      # @return [Float] 0.0–100.0
      def red_p
        percentages[0]
      end

      # Returns the green channel as a percentage.
      #
      # @return [Float] 0.0–100.0
      def green_p
        percentages[1]
      end

      # Returns the blue channel as a percentage.
      #
      # @return [Float] 0.0–100.0
      def blue_p
        percentages[2]
      end

      # Returns a new RGBTriple with each channel inverted (255 - value).
      #
      # @return [RGBTriple] the inverted color
      def invert
        self.class.new(255 - red, 255 - green, 255 - blue)
      end

      # Returns `true` if all three channels are equal and not pure
      # black or white.
      #
      # @return [Boolean] whether the color is a non-trivial gray
      def gray?
        red != 0 && red != 0xff && red == green && green == blue && blue == red
      end

      # Returns the color as an HTML hex string.
      #
      # @return [String] e.g. `'#ff8800'`
      def html
        '#%02x%02x%02x' % @values
      end

      # Returns the color as a CSS `rgb()` string.
      #
      # @param percentage [Boolean] use percentages instead of integer
      #   values (default: false)
      # @return [String] e.g. `'rgb(255, 136, 0)'` or
      #   `'rgb(100.0%, 53.3%, 0.0%)'`
      def css(percentage: false)
        if percentage
          "rgb(%s%%,%s%%,%s%%)" % percentages
        else
          "rgb(%u,%u,%u)" % @values
        end
      end

      # Returns self, satisfying the duck-typed `to_rgb_triple` protocol.
      #
      # @return [RGBTriple] self
      def to_rgb_triple
        self
      end

      # Returns the HSL equivalent of this color.
      #
      # @return [Term::ANSIColor::HSLTriple] the converted triple
      def to_hsl_triple
        Term::ANSIColor::HSLTriple.from_rgb_triple(self)
      end

      # @!attribute [r] values
      #   @api protected
      #   @return [Array<Integer>] the `[red, green, blue]` channel values
      attr_reader :values
      protected :values

      # Returns a copy of the channel values.
      #
      # @return [Array<Integer>] `[red, green, blue]`
      def to_a
        @values.dup
      end

      # Compares this color with another for equality.
      #
      # @param other [#to_rgb_triple] the other color to compare
      # @return [Boolean] whether both colors have identical channels
      def ==(other)
        @values == other.to_rgb_triple.values
      end

      # Returns a string colored with this color via
      # `Term::ANSIColor.color`.
      #
      # @param string [String] the text to color
      # @return [String] the ANSI-colored string
      def color(string)
        Term::ANSIColor.color(self, string)
      end

      # Computes the perceptual color distance to another color.
      #
      # @param other [#to_rgb_triple] the other color
      # @param options [Hash] distance options
      # @option options [Term::ANSIColor::RGBColorMetrics] :metric the
      #   distance metric (default: CIELab)
      # @return [Float] the distance value; lower means more similar
      def distance_to(other, options = {})
        options[:metric] ||= RGBColorMetrics::CIELab
        options[:metric].distance(self, other)
      end

      # Duplicates the instance, ensuring the `@values` array is
      # deep-copied so mutations do not leak between objects.
      #
      # @param other [RGBTriple] the original instance
      # @api private
      def initialize_copy(other)
        r = super
        other.instance_variable_set :@values, @values.dup
        r
      end

      # Generates a color gradient from this color to another.
      #
      # @param other [#to_rgb_triple] the target color
      # @param options [Hash] gradient options
      # @option options [Integer] :steps the number of intermediate
      #   colors including both endpoints (default: 16)
      # @return [Array<RGBTriple>] the gradient colors from self to other
      # @raise [ArgumentError] if fewer than 2 steps are requested
      def gradient_to(other, options = {})
        options[:steps] ||= 16
        steps = options[:steps].to_i
        steps < 2 and raise ArgumentError, 'at least 2 steps are required'
        changes = other.values.zip(@values).map { |x, y| x - y }
        current = self
        gradient = [ current.dup ]
        s = steps - 1
        while s > 1
          current = current.dup
          gradient << current
          3.times do |i|
            current.values[i] += changes[i] / (steps - 1)
          end
          s -= 1
        end
        gradient << other
      end

      # Forwards unrecognized methods to #to_hsl_triple, enabling
      # HSL manipulation (`lighten`, `saturate`, `complement`, etc.)
      # directly on an RGBTriple.
      #
      # @see Term::ANSIColor::HSLTriple
      def method_missing(name, *args, &block)
        if Term::ANSIColor::HSLTriple.method_defined?(name)
          to_hsl_triple.send(name, *args, &block)
        else
          super
        end
      end
    end
  end
end
