module Term
  module ANSIColor
    # Shared helper modules for the color-distance metrics defined in
    # `Term::ANSIColor::RGBColorMetrics`.
    module RGBColorMetricsHelpers
      # Provides a weighted Euclidean distance calculator for any object
      # exposing a protected `values` array of numeric components.
      module WeightedEuclideanDistance
        # Computes the weighted Euclidean distance between `self` and `other`.
        #
        # @param other [Object] an object responding to `values` with the
        #   same number of components as `self`
        # @param weights [Array<Float>] per-component weights; equal weight
        #   (1.0) for every component by default
        # @return [Float] the weighted Euclidean distance
        def weighted_euclidean_distance_to(other, weights = [ 1.0 ] * values.size)
          sum = 0.0
          values.zip(other.values, weights) do |s, o, w|
            sum += w * (s - o) ** 2
          end
          Math.sqrt(sum)
        end
      end

      # Provides sRGB gamma linearization for color-space conversions.
      # Mix in via `extend` to gain the private helper methods.
      module NormalizeRGBTriple
        private

        # Linearizes a single sRGB channel value (0-255) by applying the
        # inverse of the sRGB transfer function.
        #
        # @param v [Integer] the 8-bit sRGB channel value
        # @return [Float] the linearized value
        def normalize(v)
          v /= 255.0
          if v <= 0.04045
            v / 12
          else
            ( (v + 0.055) / 1.055 ) ** 2.4
          end
        end

        # Linearizes all three channels of an RGB triple at once.
        #
        # @param rgb_triple [Term::ANSIColor::RGBTriple] the triple to linearize
        # @return [Array<Float>] the linearized [r, g, b] values
        def normalize_rgb_triple(rgb_triple)
          [
            normalize(rgb_triple.red),
            normalize(rgb_triple.green),
            normalize(rgb_triple.blue),
          ]
        end
      end
    end

    # A registry of color-distance metrics. Each metric is a module exposing
    # a class-level `distance(rgb1, rgb2)` method. Resolve a metric by name
    # with `RGBColorMetrics.metric` and list available names with `metrics`.
    module RGBColorMetrics
      # Resolves a metric module by name, raising if unknown.
      #
      # @param name [Symbol, String] the metric name (e.g. `:CIELab`)
      # @return [Module] the metric module
      # @raise [ArgumentError] if no such metric is defined
      def self.metric(name)
        metric?(name) or raise ArgumentError, "unknown metric #{name.inspect}"
      end

      # Returns the metric module for +name+ if it is defined, nil otherwise.
      #
      # @param name [Symbol, String] the metric name
      # @return [Module, nil] the metric module, or nil if not defined
      def self.metric?(name)
        if const_defined?(name)
          const_get name
        end
      end

      # Lists the names of all available color-distance metrics.
      #
      # @return [Array<Symbol>] the metric names
      def self.metrics
        constants.map(&:to_sym)
      end

      # Plain unweighted Euclidean distance in RGB space.
      # Implements color distance how the old greeks and most donkeys would…
      module Euclidean
        # Computes the unweighted Euclidean distance between two RGB triples.
        #
        # @param rgb1 [Term::ANSIColor::RGBTriple] the first color
        # @param rgb2 [Term::ANSIColor::RGBTriple] the second color
        # @return [Float] the distance
        def self.distance(rgb1, rgb2)
          rgb1.weighted_euclidean_distance_to rgb2
        end
      end

      # Weighted Euclidean distance using the NTSC luminance coefficients
      # (R 0.299, G 0.587, B 0.114).
      # Implements color distance the best way everybody knows…
      module NTSC
        # Computes the NTSC-weighted Euclidean distance between two RGB
        # triples.
        #
        # @param rgb1 [Term::ANSIColor::RGBTriple] the first color
        # @param rgb2 [Term::ANSIColor::RGBTriple] the second color
        # @return [Float] the distance
        def self.distance(rgb1, rgb2)
          rgb1.weighted_euclidean_distance_to rgb2, [ 0.299, 0.587, 0.114 ]
        end
      end

      # Perceptual distance using luminance-dependent channel weighting,
      # as described in the CompuPhase color-metric reference.
      # Implements color distance as given in:
      #   http://www.compuphase.com/cmetric.htm
      module CompuPhase
        # Computes the CompuPhase weighted distance between two RGB triples.
        #
        # @param rgb1 [Term::ANSIColor::RGBTriple] the first color
        # @param rgb2 [Term::ANSIColor::RGBTriple] the second color
        # @return [Float] the distance
        def self.distance(rgb1, rgb2)
          rmean = (rgb1.red + rgb2.red) / 2
          rgb1.weighted_euclidean_distance_to rgb2,
              [ 2 + (rmean >> 8), 4, 2 + ((255 - rmean) >> 8) ]
        end
      end

      # Distance computed in the YUV color space (luminance + two chroma
      # channels).
      module YUV
        # An internal YUV color-space triple.
        class YUVTriple < Struct.new(:y, :u, :v)
          include RGBColorMetricsHelpers::WeightedEuclideanDistance

          # Converts an RGB triple into a YUVTriple.
          #
          # @param rgb_triple [Term::ANSIColor::RGBTriple] the color to convert
          # @return [YUVTriple] the converted triple
          def self.from_rgb_triple(rgb_triple)
            r, g, b = rgb_triple.red, rgb_triple.green, rgb_triple.blue
            y = (0.299 * r + 0.587 * g + 0.114 * b).round
            u = ((b - y) * 0.492).round
            v = ((r - y) * 0.877).round
            new(y, u, v)
          end
        end

        # Computes the Euclidean distance between two RGB triples after
        # converting them to YUV space.
        #
        # @param rgb1 [Term::ANSIColor::RGBTriple] the first color
        # @param rgb2 [Term::ANSIColor::RGBTriple] the second color
        # @return [Float] the distance
        def self.distance(rgb1, rgb2)
          yuv1 = YUVTriple.from_rgb_triple(rgb1)
          yuv2 = YUVTriple.from_rgb_triple(rgb2)
          yuv1.weighted_euclidean_distance_to yuv2
        end
      end

      # Distance computed in the CIE XYZ color space (linearized sRGB).
      module CIEXYZ
        # An internal CIE XYZ color-space triple.
        class CIEXYZTriple < Struct.new(:x, :y, :z)
          include RGBColorMetricsHelpers::WeightedEuclideanDistance
          extend RGBColorMetricsHelpers::NormalizeRGBTriple

          # Converts an RGB triple into a CIEXYZTriple.
          #
          # @param rgb_triple [Term::ANSIColor::RGBTriple] the color to convert
          # @return [CIEXYZTriple] the converted triple
          def self.from_rgb_triple(rgb_triple)
            r, g, b = normalize_rgb_triple rgb_triple

            x =  0.436052025 * r + 0.385081593 * g + 0.143087414 * b
            y =  0.222491598 * r + 0.71688606  * g + 0.060621486 * b
            z =  0.013929122 * r + 0.097097002 * g + 0.71418547  * b

            x *= 255
            y *= 255
            z *= 255

            new(x.round, y.round, z.round)
          end
        end

        # Computes the Euclidean distance between two RGB triples after
        # converting them to CIE XYZ space.
        #
        # @param rgb1 [Term::ANSIColor::RGBTriple] the first color
        # @param rgb2 [Term::ANSIColor::RGBTriple] the second color
        # @return [Float] the distance
        def self.distance(rgb1, rgb2)
          xyz1 = CIEXYZTriple.from_rgb_triple(rgb1)
          xyz2 = CIEXYZTriple.from_rgb_triple(rgb2)
          xyz1.weighted_euclidean_distance_to xyz2
        end
      end

      # Distance computed in the CIE L*a*b* color space, the default metric
      # for perceptually uniform color comparison.
      module CIELab
        # An internal CIE L*a*b* color-space triple.
        class CIELabTriple < Struct.new(:l, :a, :b)
          include RGBColorMetricsHelpers::WeightedEuclideanDistance
          extend RGBColorMetricsHelpers::NormalizeRGBTriple

          # Converts an RGB triple into a CIELabTriple.
          #
          # @param rgb_triple [Term::ANSIColor::RGBTriple] the color to convert
          # @return [CIELabTriple] the converted triple
          def self.from_rgb_triple(rgb_triple)
            r, g, b = normalize_rgb_triple rgb_triple

            x =  0.436052025 * r + 0.385081593 * g + 0.143087414 * b
            y =  0.222491598 * r + 0.71688606  * g + 0.060621486 * b
            z =  0.013929122 * r + 0.097097002 * g + 0.71418547  * b

            xr = x / 0.964221
            yr = y
            zr = z / 0.825211

            eps = 216.0 / 24389
            k = 24389.0 / 27

            fx = xr > eps ? xr ** (1.0 / 3) : (k * xr + 16) / 116
            fy = yr > eps ? yr ** (1.0 / 3) : (k * yr + 16) / 116
            fz = zr > eps ? zr ** (1.0 / 3) : (k * zr + 16) / 116

            l = 2.55 * ((116 * fy) - 16)
            a = 500 * (fx - fy)
            b = 200 * (fy - fz)

            new(l.round, a.round, b.round)
          end
        end

        # Computes the Euclidean distance between two RGB triples after
        # converting them to CIE L*a*b* space.
        #
        # @param rgb1 [Term::ANSIColor::RGBTriple] the first color
        # @param rgb2 [Term::ANSIColor::RGBTriple] the second color
        # @return [Float] the distance
        def self.distance(rgb1, rgb2)
          lab1 = CIELabTriple.from_rgb_triple(rgb1)
          lab2 = CIELabTriple.from_rgb_triple(rgb2)
          lab1.weighted_euclidean_distance_to lab2
        end
      end
    end
  end
end
