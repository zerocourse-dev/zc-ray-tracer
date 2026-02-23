# frozen_string_literal: true

require "spec_helper"

RSpec.describe Vec3 do
  describe "#initialize" do
    it "stores x, y, z components" do
      v = Vec3.new(1.0, 2.0, 3.0)
      expect(v.x).to eq(1.0)
      expect(v.y).to eq(2.0)
      expect(v.z).to eq(3.0)
    end

    it "defaults to zero vector" do
      v = Vec3.new
      expect(v.x).to eq(0.0)
      expect(v.y).to eq(0.0)
      expect(v.z).to eq(0.0)
    end
  end

  describe "arithmetic" do
    let(:a) { Vec3.new(1, 2, 3) }
    let(:b) { Vec3.new(4, 5, 6) }

    it "adds two vectors" do
      result = a + b
      expect(result).to eq(Vec3.new(5, 7, 9))
    end

    it "subtracts two vectors" do
      result = b - a
      expect(result).to eq(Vec3.new(3, 3, 3))
    end

    it "multiplies by scalar" do
      result = a * 2
      expect(result).to eq(Vec3.new(2, 4, 6))
    end

    it "multiplies element-wise by Vec3" do
      result = a * b
      expect(result).to eq(Vec3.new(4, 10, 18))
    end

    it "divides by scalar" do
      result = Vec3.new(2, 4, 6) / 2
      expect(result).to eq(Vec3.new(1, 2, 3))
    end

    it "negates a vector" do
      result = -a
      expect(result).to eq(Vec3.new(-1, -2, -3))
    end
  end

  describe "#dot" do
    it "computes dot product" do
      a = Vec3.new(1, 2, 3)
      b = Vec3.new(4, 5, 6)
      expect(a.dot(b)).to eq(32.0)
    end

    it "dot product of perpendicular vectors is zero" do
      expect(Vec3.new(1, 0, 0).dot(Vec3.new(0, 1, 0))).to eq(0.0)
    end
  end

  describe "#cross" do
    it "computes cross product" do
      i = Vec3.new(1, 0, 0)
      j = Vec3.new(0, 1, 0)
      expect(i.cross(j)).to eq(Vec3.new(0, 0, 1))
    end

    it "cross product is anti-commutative" do
      a = Vec3.new(1, 2, 3)
      b = Vec3.new(4, 5, 6)
      expect(a.cross(b)).to eq(-(b.cross(a)))
    end
  end

  describe "#length" do
    it "computes vector length" do
      v = Vec3.new(3, 4, 0)
      expect(v.length).to eq(5.0)
    end

    it "unit vectors have length 1" do
      v = Vec3.new(1, 0, 0)
      expect(v.length).to eq(1.0)
    end
  end

  describe "#length_squared" do
    it "computes squared length" do
      v = Vec3.new(3, 4, 0)
      expect(v.length_squared).to eq(25.0)
    end
  end

  describe "#unit" do
    it "normalizes to unit length" do
      v = Vec3.new(3, 4, 0)
      u = v.unit
      expect(u.length).to be_within(1e-10).of(1.0)
    end

    it "preserves direction" do
      v = Vec3.new(0, 0, 5)
      u = v.unit
      expect(u).to eq(Vec3.new(0, 0, 1))
    end
  end
end

RSpec.describe Ray do
  describe "#initialize" do
    it "stores origin and direction" do
      origin = Vec3.new(0, 0, 0)
      direction = Vec3.new(1, 0, 0)
      ray = Ray.new(origin, direction)
      expect(ray.origin).to eq(origin)
      expect(ray.direction).to eq(direction)
    end
  end

  describe "#at" do
    it "computes point along the ray" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(1, 0, 0))
      expect(ray.at(2.0)).to eq(Vec3.new(2, 0, 0))
    end

    it "works with negative t" do
      ray = Ray.new(Vec3.new(1, 1, 1), Vec3.new(0, 0, -1))
      expect(ray.at(3.0)).to eq(Vec3.new(1, 1, -2))
    end
  end
end

RSpec.describe Sphere do
  let(:material) { Diffuse.new(Vec3.new(0.5, 0.5, 0.5)) }

  describe "#initialize" do
    it "stores center, radius, and material" do
      s = Sphere.new(Vec3.new(0, 0, -1), 0.5, material)
      expect(s.center).to eq(Vec3.new(0, 0, -1))
      expect(s.radius).to eq(0.5)
      expect(s.material).to eq(material)
    end
  end

  describe "#hit" do
    let(:sphere) { Sphere.new(Vec3.new(0, 0, -1), 0.5, material) }

    it "detects a direct hit" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
      hit = sphere.hit(ray, 0.001, Float::INFINITY)
      expect(hit).not_to be_nil
      expect(hit.t).to be_within(0.001).of(0.5)
    end

    it "returns nil for a miss" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 1, 0))
      hit = sphere.hit(ray, 0.001, Float::INFINITY)
      expect(hit).to be_nil
    end

    it "computes correct normal at hit point" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
      hit = sphere.hit(ray, 0.001, Float::INFINITY)
      # Normal at the front of the sphere should point toward the camera
      expect(hit.normal.z).to be > 0
    end

    it "respects t_min boundary" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
      hit = sphere.hit(ray, 0.6, Float::INFINITY)
      # Nearest hit is at t=0.5, which is below t_min=0.6
      # Next hit is at t=1.5 (back of sphere)
      expect(hit).not_to be_nil
      expect(hit.t).to be > 0.6
    end

    it "respects t_max boundary" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
      hit = sphere.hit(ray, 0.001, 0.4)
      # Nearest hit is at t=0.5, which exceeds t_max=0.4
      expect(hit).to be_nil
    end

    it "sets front_face correctly" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
      hit = sphere.hit(ray, 0.001, Float::INFINITY)
      expect(hit.front_face).to be true
    end

    it "stores the material in the hit record" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
      hit = sphere.hit(ray, 0.001, Float::INFINITY)
      expect(hit.material).to eq(material)
    end
  end
end

RSpec.describe Camera do
  let(:camera) do
    Camera.new(
      look_from: Vec3.new(0, 0, 0),
      look_at: Vec3.new(0, 0, -1),
      vup: Vec3.new(0, 1, 0),
      vfov: 90.0,
      aspect_ratio: 2.0
    )
  end

  describe "#get_ray" do
    it "returns a Ray" do
      ray = camera.get_ray(0.5, 0.5)
      expect(ray).to be_a(Ray)
    end

    it "center ray points roughly forward" do
      ray = camera.get_ray(0.5, 0.5)
      expect(ray.direction.z).to be < 0
    end

    it "ray origin is camera position" do
      ray = camera.get_ray(0.5, 0.5)
      expect(ray.origin).to eq(Vec3.new(0, 0, 0))
    end

    it "left and right rays diverge horizontally" do
      left = camera.get_ray(0.0, 0.5)
      right = camera.get_ray(1.0, 0.5)
      expect(left.direction.x).to be < right.direction.x
    end
  end
end

RSpec.describe Diffuse do
  it "stores albedo" do
    mat = Diffuse.new(Vec3.new(0.8, 0.3, 0.3))
    expect(mat.albedo).to eq(Vec3.new(0.8, 0.3, 0.3))
  end

  it "scatters with attenuation equal to albedo" do
    mat = Diffuse.new(Vec3.new(0.5, 0.5, 0.5))
    hit = HitRecord.new
    hit.point = Vec3.new(0, 0, 0)
    hit.normal = Vec3.new(0, 1, 0)
    hit.front_face = true

    ray = Ray.new(Vec3.new(0, 1, 0), Vec3.new(0, -1, 0))
    result = mat.scatter(ray, hit)
    expect(result).not_to be_nil
    scattered, attenuation = result
    expect(scattered).to be_a(Ray)
    expect(attenuation).to eq(Vec3.new(0.5, 0.5, 0.5))
  end
end

RSpec.describe Metal do
  it "stores albedo and fuzz" do
    mat = Metal.new(Vec3.new(0.8, 0.8, 0.8), 0.3)
    expect(mat.albedo).to eq(Vec3.new(0.8, 0.8, 0.8))
    expect(mat.fuzz).to eq(0.3)
  end

  it "clamps fuzz to 1.0" do
    mat = Metal.new(Vec3.new(0.8, 0.8, 0.8), 5.0)
    expect(mat.fuzz).to be <= 1.0
  end

  it "reflects a ray about the normal" do
    mat = Metal.new(Vec3.new(1, 1, 1), 0.0)
    hit = HitRecord.new
    hit.point = Vec3.new(0, 0, 0)
    hit.normal = Vec3.new(0, 1, 0)
    hit.front_face = true

    # Ray coming in at 45 degrees
    ray = Ray.new(Vec3.new(-1, 1, 0), Vec3.new(1, -1, 0).unit)
    result = mat.scatter(ray, hit)
    expect(result).not_to be_nil
    scattered, _attenuation = result
    # Reflected ray should go upward
    expect(scattered.direction.y).to be > 0
  end
end

RSpec.describe Glass do
  it "stores refraction index" do
    mat = Glass.new(1.5)
    expect(mat.refraction_index).to eq(1.5)
  end

  it "scatters with white attenuation (glass doesn't absorb color)" do
    mat = Glass.new(1.5)
    hit = HitRecord.new
    hit.point = Vec3.new(0, 0, 0)
    hit.normal = Vec3.new(0, 0, 1)
    hit.front_face = true

    ray = Ray.new(Vec3.new(0, 0, 1), Vec3.new(0, 0, -1))
    result = mat.scatter(ray, hit)
    expect(result).not_to be_nil
    _scattered, attenuation = result
    expect(attenuation).to eq(Vec3.new(1, 1, 1))
  end
end

RSpec.describe Renderer do
  let(:renderer) { Renderer.new(width: 4, height: 2) }

  describe "#initialize" do
    it "stores dimensions" do
      expect(renderer.width).to eq(4)
      expect(renderer.height).to eq(2)
    end
  end

  describe ".to_color" do
    it "converts 1.0 to 255" do
      expect(Renderer.to_color(1.0)).to eq(255)
    end

    it "converts 0.0 to 0" do
      expect(Renderer.to_color(0.0)).to eq(0)
    end

    it "clamps values above 1.0" do
      expect(Renderer.to_color(1.5)).to eq(255)
    end

    it "clamps negative values to 0" do
      expect(Renderer.to_color(-0.5)).to eq(0)
    end

    it "applies gamma correction (sqrt)" do
      # sqrt(0.25) = 0.5, 0.5 * 255 = 127.5 → 127
      result = Renderer.to_color(0.25)
      expect(result).to eq(127)
    end
  end

  describe "#ray_color" do
    it "returns sky blue for rays that miss everything" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
      color = renderer.ray_color(ray, [], 50)
      # Looking straight ahead: t ≈ 0.5
      expect(color.x).to be_between(0.4, 1.0)
      expect(color.y).to be_between(0.5, 1.0)
      expect(color.z).to be_between(0.8, 1.0)
    end

    it "returns black at max depth" do
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
      color = renderer.ray_color(ray, [], 0)
      expect(color).to eq(Vec3.new(0, 0, 0))
    end

    it "returns color influenced by diffuse material" do
      mat = Diffuse.new(Vec3.new(0.5, 0.5, 0.5))
      sphere = Sphere.new(Vec3.new(0, 0, -1), 0.5, mat)
      ray = Ray.new(Vec3.new(0, 0, 0), Vec3.new(0, 0, -1))
      color = renderer.ray_color(ray, [sphere], 50)
      # Should be some grayish color (not pure sky blue)
      expect(color.x).to be_between(0.0, 0.6)
    end
  end

  describe "#render" do
    it "outputs valid PPM format" do
      camera = Camera.new(
        look_from: Vec3.new(0, 0, 0),
        look_at: Vec3.new(0, 0, -1),
        vup: Vec3.new(0, 1, 0),
        vfov: 90.0,
        aspect_ratio: 2.0
      )
      ppm = renderer.render([], camera)
      lines = ppm.lines
      expect(lines[0].strip).to eq("P3")
      expect(lines[1].strip).to eq("4 2")
      expect(lines[2].strip).to eq("255")
      # Should have width * height color lines after header
      expect(lines.length).to eq(3 + 4 * 2)
    end
  end
end

RSpec.describe "Helper functions" do
  describe "reflect" do
    it "reflects a vector about a normal" do
      v = Vec3.new(1, -1, 0)
      n = Vec3.new(0, 1, 0)
      reflected = reflect(v, n)
      expect(reflected.x).to be_within(0.001).of(1.0)
      expect(reflected.y).to be_within(0.001).of(1.0)
    end
  end

  describe "refract" do
    it "refracts a perpendicular ray without bending" do
      uv = Vec3.new(0, 0, -1)
      n = Vec3.new(0, 0, 1)
      result = refract(uv, n, 1.0)
      expect(result.z).to be_within(0.001).of(-1.0)
    end
  end

  describe "schlick" do
    it "returns low reflectance at perpendicular incidence" do
      # Glass (n=1.5): r0 = ((1-1.5)/(1+1.5))^2 = 0.04
      r = schlick(1.0, 1.5)
      expect(r).to be_within(0.01).of(0.04)
    end

    it "returns high reflectance at grazing angles" do
      r = schlick(0.0, 1.5)
      expect(r).to be_within(0.01).of(1.0)
    end
  end

  describe "random_unit_vector" do
    it "returns a unit vector" do
      v = random_unit_vector
      expect(v.length).to be_within(0.01).of(1.0)
    end
  end
end
