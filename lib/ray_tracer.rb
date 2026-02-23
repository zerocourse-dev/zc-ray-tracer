# frozen_string_literal: true

# Ray Tracer
#
# Build a ray tracer from scratch! Implement 3D vector math, ray-sphere
# intersection, materials (diffuse, metal, glass), a camera, and a renderer
# that outputs PPM images.
#
# Hint: Start with Vec3, then Ray, then Sphere#hit, then Renderer#ray_color,
# then Camera, then the Material classes (Diffuse, Metal, Glass).

# 3D vector / point / color representation.
# Used for positions, directions, and RGB colors.
class Vec3
  attr_accessor :x, :y, :z

  # Create a new 3D vector.
  #
  # @param x [Float]
  # @param y [Float]
  # @param z [Float]
  #
  # @example
  #   v = Vec3.new(1.0, 2.0, 3.0)
  #   v.x  #=> 1.0
  def initialize(x = 0.0, y = 0.0, z = 0.0)
    raise NotImplementedError, "Implement Vec3#initialize"
  end

  # Vector addition.
  #
  # @param other [Vec3]
  # @return [Vec3]
  #
  # @example
  #   Vec3.new(1, 2, 3) + Vec3.new(4, 5, 6)  #=> Vec3(5, 7, 9)
  def +(other)
    raise NotImplementedError, "Implement Vec3#+"
  end

  # Vector subtraction.
  #
  # @param other [Vec3]
  # @return [Vec3]
  def -(other)
    raise NotImplementedError, "Implement Vec3#-"
  end

  # Element-wise multiplication (by scalar or Vec3).
  #
  # @param other [Float, Vec3] scalar or vector
  # @return [Vec3]
  #
  # @example
  #   Vec3.new(1, 2, 3) * 2    #=> Vec3(2, 4, 6)
  #   Vec3.new(1, 2, 3) * Vec3.new(2, 3, 4)  #=> Vec3(2, 6, 12)
  def *(other)
    raise NotImplementedError, "Implement Vec3#*"
  end

  # Scalar division.
  #
  # @param scalar [Float]
  # @return [Vec3]
  def /(scalar)
    raise NotImplementedError, "Implement Vec3#/"
  end

  # Unary negation.
  #
  # @return [Vec3]
  def -@
    raise NotImplementedError, "Implement Vec3#-@"
  end

  # Dot product.
  #
  # @param other [Vec3]
  # @return [Float]
  #
  # @example
  #   Vec3.new(1, 2, 3).dot(Vec3.new(4, 5, 6))  #=> 32.0
  def dot(other)
    raise NotImplementedError, "Implement Vec3#dot"
  end

  # Cross product.
  #
  # @param other [Vec3]
  # @return [Vec3]
  def cross(other)
    raise NotImplementedError, "Implement Vec3#cross"
  end

  # Vector length (magnitude).
  #
  # @return [Float]
  def length
    raise NotImplementedError, "Implement Vec3#length"
  end

  # Squared length (avoids sqrt, useful for comparisons).
  #
  # @return [Float]
  def length_squared
    raise NotImplementedError, "Implement Vec3#length_squared"
  end

  # Unit vector (normalized to length 1).
  #
  # @return [Vec3]
  def unit
    raise NotImplementedError, "Implement Vec3#unit"
  end

  # Equality check (within floating point tolerance).
  #
  # @param other [Vec3]
  # @return [Boolean]
  def ==(other)
    raise NotImplementedError, "Implement Vec3#=="
  end

  # Check if vector is near zero (all components < 1e-8).
  #
  # @return [Boolean]
  def near_zero?
    raise NotImplementedError, "Implement Vec3#near_zero?"
  end

  def to_s
    "Vec3(#{x}, #{y}, #{z})"
  end
end

# A ray with an origin point and a direction vector.
# Represents a line: P(t) = origin + t * direction
class Ray
  attr_reader :origin, :direction

  # Create a ray.
  #
  # @param origin [Vec3] the starting point
  # @param direction [Vec3] the direction (not necessarily normalized)
  def initialize(origin, direction)
    raise NotImplementedError, "Implement Ray#initialize"
  end

  # Compute the point at parameter t along the ray.
  # P(t) = origin + t * direction
  #
  # @param t [Float] the parameter
  # @return [Vec3] the point
  #
  # @example
  #   ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(1, 0, 0))
  #   ray.at(2.0)  #=> Vec3(2, 0, 0)
  def at(t)
    raise NotImplementedError, "Implement Ray#at"
  end
end

# Records information about a ray-object intersection.
# This is a pre-built data class — you don't need to modify it.
HitRecord = Struct.new(:point, :normal, :t, :front_face, :material) do
  # Set the face normal so it always points against the ray.
  # This is important for determining inside vs outside of objects.
  #
  # @param ray [Ray] the incoming ray
  # @param outward_normal [Vec3] the geometric surface normal (pointing outward)
  def set_face_normal(ray, outward_normal)
    self.front_face = ray.direction.dot(outward_normal) < 0
    self.normal = front_face ? outward_normal : -outward_normal
  end
end

# A sphere defined by a center point, radius, and material.
class Sphere
  attr_reader :center, :radius, :material

  # Create a sphere.
  #
  # @param center [Vec3] center point
  # @param radius [Float] radius
  # @param material [Material] the sphere's material (Diffuse, Metal, or Glass)
  def initialize(center, radius, material = nil)
    raise NotImplementedError, "Implement Sphere#initialize"
  end

  # Test if a ray hits this sphere within a given t range.
  # Uses the quadratic formula for ray-sphere intersection.
  #
  # Returns a HitRecord if hit, nil if missed.
  #
  # @param ray [Ray]
  # @param t_min [Float] minimum t value (avoid self-intersection)
  # @param t_max [Float] maximum t value
  # @return [HitRecord, nil]
  #
  # @example
  #   sphere = Sphere.new(Vec3.new(0, 0, -1), 0.5)
  #   ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
  #   hit = sphere.hit(ray, 0.001, Float::INFINITY)
  #   hit.t  #=> 0.5
  def hit(ray, t_min, t_max)
    raise NotImplementedError, "Implement Sphere#hit"
  end
end

# Camera that generates rays for each pixel.
class Camera
  # Create a camera.
  #
  # @param look_from [Vec3] camera position
  # @param look_at [Vec3] point the camera looks at
  # @param vup [Vec3] world up direction (usually Vec3(0,1,0))
  # @param vfov [Float] vertical field of view in degrees
  # @param aspect_ratio [Float] width/height ratio
  def initialize(look_from:, look_at:, vup:, vfov:, aspect_ratio:)
    raise NotImplementedError, "Implement Camera#initialize"
  end

  # Generate a ray from the camera through pixel coordinates (u, v).
  # u and v are in [0, 1] representing horizontal and vertical position.
  #
  # @param u [Float] horizontal coordinate (0 = left, 1 = right)
  # @param v [Float] vertical coordinate (0 = bottom, 1 = top)
  # @return [Ray]
  def get_ray(u, v)
    raise NotImplementedError, "Implement Camera#get_ray"
  end
end

# Base material class. Subclasses implement scatter.
class Material
  # Compute the scattered ray and attenuation color for a hit.
  #
  # @param ray [Ray] the incoming ray
  # @param hit [HitRecord] the intersection record
  # @return [Array(Ray, Vec3), nil] [scattered_ray, attenuation] or nil if absorbed
  def scatter(ray, hit)
    raise NotImplementedError, "Implement scatter in subclass"
  end
end

# Diffuse (Lambertian) material — scatters light in random directions.
class Diffuse < Material
  attr_reader :albedo

  # @param albedo [Vec3] the color/reflectance (RGB, each 0-1)
  #
  # @example
  #   mat = Diffuse.new(Vec3.new(0.8, 0.3, 0.3))  # reddish
  def initialize(albedo)
    raise NotImplementedError, "Implement Diffuse#initialize"
  end

  # Scatter: new direction = hit normal + random unit vector.
  # If the scattered direction is near zero, use the normal instead.
  #
  # @param ray [Ray]
  # @param hit [HitRecord]
  # @return [Array(Ray, Vec3)] [scattered_ray, attenuation]
  def scatter(ray, hit)
    raise NotImplementedError, "Implement Diffuse#scatter"
  end
end

# Metal material — reflects rays like a mirror.
class Metal < Material
  attr_reader :albedo, :fuzz

  # @param albedo [Vec3] the color/reflectance
  # @param fuzz [Float] fuzziness factor (0 = perfect mirror, 1 = very fuzzy)
  def initialize(albedo, fuzz = 0.0)
    raise NotImplementedError, "Implement Metal#initialize"
  end

  # Scatter: reflect the ray about the surface normal.
  # Add fuzz by adding a random vector scaled by fuzz factor.
  # Absorb (return nil) if the reflected ray goes into the surface.
  #
  # @param ray [Ray]
  # @param hit [HitRecord]
  # @return [Array(Ray, Vec3), nil]
  def scatter(ray, hit)
    raise NotImplementedError, "Implement Metal#scatter"
  end
end

# Glass (dielectric) material — refracts and reflects light.
class Glass < Material
  attr_reader :refraction_index

  # @param refraction_index [Float] index of refraction (glass ~1.5, water ~1.33)
  def initialize(refraction_index)
    raise NotImplementedError, "Implement Glass#initialize"
  end

  # Scatter: refract using Snell's law, or reflect if total internal reflection.
  # Uses Schlick's approximation for reflectance at steep angles.
  #
  # @param ray [Ray]
  # @param hit [HitRecord]
  # @return [Array(Ray, Vec3)]
  def scatter(ray, hit)
    raise NotImplementedError, "Implement Glass#scatter"
  end
end

# The main ray tracer renderer.
class Renderer
  attr_reader :width, :height, :max_depth, :samples_per_pixel

  # Create a renderer.
  #
  # @param width [Integer] image width in pixels
  # @param height [Integer] image height in pixels
  # @param max_depth [Integer] maximum ray bounce depth (default: 50)
  # @param samples_per_pixel [Integer] anti-aliasing samples (default: 1)
  def initialize(width:, height:, max_depth: 50, samples_per_pixel: 1)
    raise NotImplementedError, "Implement Renderer#initialize"
  end

  # Trace a ray into the scene and return the color.
  # - If nothing is hit, return sky gradient (blue to white).
  # - If a sphere is hit, scatter the ray according to its material.
  # - If max depth is reached, return black.
  #
  # Sky gradient formula:
  #   t = 0.5 * (unit_direction.y + 1.0)
  #   (1 - t) * Vec3(1,1,1) + t * Vec3(0.5, 0.7, 1.0)
  #
  # @param ray [Ray]
  # @param spheres [Array<Sphere>] the scene objects
  # @param depth [Integer] remaining bounce depth
  # @return [Vec3] RGB color (each component 0-1)
  def ray_color(ray, spheres, depth)
    raise NotImplementedError, "Implement Renderer#ray_color"
  end

  # Render the scene to a PPM format string.
  #
  # @param spheres [Array<Sphere>] the scene objects
  # @param camera [Camera] the camera
  # @return [String] PPM image data
  #
  # @example
  #   ppm = renderer.render(spheres, camera)
  #   ppm.start_with?("P3")  #=> true
  def render(spheres, camera)
    raise NotImplementedError, "Implement Renderer#render"
  end

  # Clamp a color component to [0, 255] integer range.
  # Apply gamma correction (gamma 2 = sqrt) before clamping.
  #
  # @param value [Float] color component (0-1 range, may exceed)
  # @return [Integer] 0-255
  def self.to_color(value)
    raise NotImplementedError, "Implement Renderer.to_color"
  end
end

# Helper: generate a random Vec3 inside the unit sphere.
# Used for diffuse scattering.
#
# @return [Vec3] random vector with length < 1
def random_in_unit_sphere
  raise NotImplementedError, "Implement random_in_unit_sphere"
end

# Helper: generate a random unit Vec3 on the surface of the unit sphere.
#
# @return [Vec3] random unit vector
def random_unit_vector
  raise NotImplementedError, "Implement random_unit_vector"
end

# Helper: reflect a vector about a normal.
# v_reflected = v - 2 * dot(v, n) * n
#
# @param v [Vec3] incoming vector
# @param n [Vec3] surface normal (unit vector)
# @return [Vec3] reflected vector
def reflect(v, n)
  raise NotImplementedError, "Implement reflect"
end

# Helper: refract a vector through a surface (Snell's law).
#
# @param uv [Vec3] incoming unit vector
# @param n [Vec3] surface normal (unit vector)
# @param etai_over_etat [Float] ratio of refractive indices
# @return [Vec3] refracted vector
def refract(uv, n, etai_over_etat)
  raise NotImplementedError, "Implement refract"
end

# Helper: Schlick's approximation for glass reflectance.
#
# @param cosine [Float] cosine of the angle
# @param refraction_index [Float]
# @return [Float] reflectance probability (0-1)
def schlick(cosine, refraction_index)
  raise NotImplementedError, "Implement schlick"
end
