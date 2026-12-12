module Term
  module ANSIColor
    # An HSL (hue, saturation, lightness) color triple with
    # conversion to/from RGB and CSS, plus color manipulation
    # helpers (lighten, darken, complement, etc.).
    class HSLTriple
      # Converts an RGB color to its HSL equivalent.
      #
      # @param rgb [RGBTriple] the source RGB color
      # @return [HSLTriple] the equivalent HSL color
      def self.from_rgb_triple(rgb)
        ps = [ rgb.red / 255.0, rgb.green / 255.0, rgb.blue / 255.0 ]
        p_min = ps.min
        p_max = ps.max
        p_red, p_green, p_blue = ps

        diff = p_max - p_min
        l = (p_max + p_min) / 2

        if diff.zero?
          h = s = 0.0
        else
          if l < 0.5
            s = diff / (p_max + p_min)
          else
            s = diff / (2 - p_max - p_min)
          end

          diff_r = ( ( ( p_max - p_red ) / 6 )   + ( diff / 2 ) ) / diff
          diff_g = ( ( ( p_max - p_green ) / 6 ) + ( diff / 2 ) ) / diff
          diff_b = ( ( ( p_max - p_blue ) / 6 )  + ( diff / 2 ) ) / diff

          h = case p_max
              when p_red
                diff_b - diff_g
              when p_green
                (1 / 3.0) + diff_r - diff_b
              when p_blue
                (2 / 3.0) + diff_g - diff_r
              end

          h < 0 and h += 1
          h > 1 and h -= 1
        end
        from_hash(
          hue:        360 * h,
          saturation: 100 * s,
          lightness:  100 * l
        )
      end

      # Parses a CSS `hsl(h, s%, l%)` string.
      #
      # @param css [String] the CSS HSL string
      # @return [HSLTriple, nil] the parsed color, or `nil` if the
      #   string does not match
      def self.from_css(css)
        case css
        when /\A\s*hsl\(\s*([^,\s]+)\s*,\s*([^%\s]+)\s*%\s*,\s*([^%\s]+)\s*%\s*\)\z/
          new(Float($1), Float($2), Float($3))
        end
      end

      # Builds an HSL color from a hash with `:hue`, `:saturation`,
      # and `:lightness` keys.
      #
      # @param options [Hash] color components
      # @option options [Numeric] :hue hue in degrees (0–360)
      # @option options [Numeric] :saturation saturation (0–100)
      # @option options [Numeric] :lightness lightness (0–100)
      # @return [HSLTriple] the new color
      def self.from_hash(options)
        new(
          options[:hue].to_f,
          options[:saturation].to_f,
          options[:lightness].to_f
        )
      end

      # Coerces various types (RGBTriple, HSLTriple, Hash, String) into
      # an HSLTriple.
      #
      # @param thing [Object] the value to convert
      # @return [HSLTriple] the converted color
      # @raise [ArgumentError] if the value cannot be converted
      def self.[](thing)
        case
        when thing.respond_to?(:to_hsl_triple) then thing.to_hsl_triple
        when thing.respond_to?(:to_hash)       then from_hash(thing.to_hash)
        when thing.respond_to?(:to_str)
          thing = thing.to_str
          from_css(thing.to_str) ||
            Term::ANSIColor::RGBTriple.from_html(thing).full?(:to_hsl_triple) ||
            Term::ANSIColor::RGBTriple.from_css(thing).full?(:to_hsl_triple)
        else raise ArgumentError, "cannot convert #{thing.inspect} into #{self}"
        end
      end

      # Initializes a new HSL color. Values are clamped to valid ranges.
      #
      # @param hue [Numeric] hue in degrees (wrapped to 0–360)
      # @param saturation [Numeric] saturation (clamped to 0–100)
      # @param lightness [Numeric] lightness (clamped to 0–100)
      def initialize(hue, saturation, lightness)
        @hue        = Float(hue) % 360
        @saturation = Float(saturation).clamp(0, 100)
        @lightness  = Float(lightness).clamp(0, 100)
      end

      # @!attribute [r] hue
      #   The hue component of the color, in degrees.
      #   @return [Float] the hue value (0–360)
      attr_reader :hue

      # @!attribute [r] saturation
      #   The saturation component of the color.
      #   @return [Float] the saturation value (0–100)
      attr_reader :saturation

      # @!attribute [r] lightness
      #   The lightness component of the color.
      #   @return [Float] the lightness value (0–100)
      attr_reader :lightness

      # Returns a new HSL color with increased lightness.
      #
      # @param percentage [Numeric] the amount to add to lightness
      # @return [HSLTriple] the lightened color
      def lighten(percentage)
        self.class.new(@hue, @saturation, @lightness + percentage)
      end

      # Returns a new HSL color with decreased lightness.
      #
      # @param percentage [Numeric] the amount to subtract from lightness
      # @return [HSLTriple] the darkened color
      def darken(percentage)
        self.class.new(@hue, @saturation, @lightness - percentage)
      end

      # Returns a new HSL color with increased saturation.
      #
      # @param percentage [Numeric] the amount to add to saturation
      # @return [HSLTriple] the saturated color
      def saturate(percentage)
        self.class.new(@hue, @saturation + percentage, @lightness)
      end

      # Returns a new HSL color with decreased saturation.
      #
      # @param percentage [Numeric] the amount to subtract from saturation
      # @return [HSLTriple] the desaturated color
      def desaturate(percentage)
        self.class.new(@hue, @saturation - percentage, @lightness)
      end

      # Returns a new HSL color with the hue rotated by the given
      # number of degrees.
      #
      # @param degree [Numeric] the hue rotation in degrees
      # @return [HSLTriple] the hue-adjusted color
      def adjust_hue(degree)
        self.class.new(@hue + degree, @saturation, @lightness)
      end

      # Returns a new HSL color with zero saturation (grayscale),
      # preserving hue and lightness.
      #
      # @return [HSLTriple] the grayscale color
      def grayscale
        self.class.new(@hue, 0, @lightness)
      end

      # Returns the complementary color (hue rotated by 180°).
      #
      # @return [HSLTriple] the complementary color
      def complement
        adjust_hue(180)
      end

      # Core HSL-to-RGB conversion helper (piecewise linear interpolation).
      #
      # @param x [Float] intermediate value 1
      # @param y [Float] intermediate value 2
      # @param h [Float] fractional hue
      # @return [Float] the interpolated RGB component (0–1)
      def hue2rgb(x, y, h)
        h < 0 and h += 1
        h > 1 and h -= 1
        (6 * h) < 1 and return x + (y - x) * 6 * h
        (2 * h) < 1 and return y
        (3 * h) < 2 and return x + (y - x) * ( (2 / 3.0) - h ) * 6
        x
      end
      private :hue2rgb

      # Converts this HSL color to an RGB color.
      #
      # @return [RGBTriple] the equivalent RGB color
      def to_rgb_triple
        h = @hue        / 360.0
        s = @saturation / 100.0
        l = @lightness  / 100.0

        if s.zero?
          r = 255 * l
          g = 255 * l
          b = 255 * l
        else
           if l < 0.5
             y = l * (1 + s)
           else
             y = (l + s) - (s * l)
           end

           x = 2 * l - y

           r = 255 * hue2rgb(x, y, h + (1 / 3.0))
           g = 255 * hue2rgb(x, y, h)
           b = 255 * hue2rgb(x, y, h - (1 / 3.0))
        end
        Term::ANSIColor::RGBTriple.new(r.round, g.round, b.round)
      end

      # Returns self (satisfies the `to_hsl_triple` protocol).
      #
      # @return [HSLTriple] self
      def to_hsl_triple
        self
      end

      # Returns the CSS `hsl()` representation of this color.
      #
      # @return [String] the CSS HSL string
      def css
        "hsl(%s,%s%%,%s%%)" % [ @hue, @saturation, @lightness ]
      end

      # Compares two colors by their RGB representation.
      #
      # @param other [Object] the color to compare
      # @return [Boolean] whether the RGB values are equal
      def ==(other)
        to_rgb_triple == other.to_rgb_triple
      end

      # Delegates unknown methods to the equivalent RGB color, enabling
      # transparent use of RGB-specific API on HSL instances.
      #
      # @return [Object] the result of the delegated method
      def method_missing(name, *args, &block)
        if Term::ANSIColor::RGBTriple.method_defined?(name)
          to_rgb_triple.send(name, *args, &block)
        else
          super
        end
      end
    end
  end
end
