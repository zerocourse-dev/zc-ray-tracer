# Ray Tracer

A ZeroCourse project for Course 12.3: Computer Graphics (Week 8-10).

## What You'll Build

Build a ray tracer from scratch based on Peter Shirley's "Ray Tracing in One Weekend". Render 3D spheres with realistic materials including diffuse, metal, and glass, and output images in PPM format.

| Class | Description |
|-------|-------------|
| `Vec3` | 3D vector for positions, directions, and colors |
| `Ray` | A ray with origin and direction: P(t) = origin + t * direction |
| `Sphere` | Ray-sphere intersection using the quadratic formula |
| `Camera` | Generates rays for each pixel with configurable FOV |
| `Diffuse` | Lambertian material — scatters light randomly |
| `Metal` | Mirror-like material with optional fuzziness |
| `Glass` | Dielectric material with refraction and Schlick's approximation |
| `Renderer` | Traces rays, handles bouncing, outputs PPM images |

## Getting Started

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Run the tests (they will all fail initially):
   ```bash
   bundle exec rspec
   ```

3. Open `lib/ray_tracer.rb` and implement each class.

4. Run the tests again to check your progress.

## Tips

- Start with `Vec3` — everything depends on it. Implement `+`, `-`, `*`, `/`, `dot`, `length`, `unit` first.
- Then implement `Ray` — just stores an origin and direction, `at(t)` computes a point.
- `Sphere#hit` uses the quadratic formula: solve `a*t^2 + 2*half_b*t + c = 0` where the ray intersects the sphere.
- `Renderer#ray_color` is the heart of the ray tracer: trace a ray, find the closest hit, scatter, recurse.
- The sky gradient is: `t = 0.5 * (direction.y + 1)`, blend white→blue.
- `reflect(v, n) = v - 2*dot(v,n)*n` — one line!
- `refract` uses Snell's law: split into perpendicular and parallel components.
- `schlick` approximates Fresnel reflectance: `r0 + (1-r0)*(1-cos)^5`.

## Running Tests

```bash
bundle exec rspec                      # Run all tests
bundle exec rspec --format doc         # Verbose output
bundle exec rspec spec/ -e "Vec3"      # Run only vector tests
```
