include("utils.jl")

# Use all 500,000 points against the same union polygon.
points = collect(domain(read_points()))
polygon = read_polygon()

point_intersections(points, polygon) = map(p -> intersects(p, polygon), points)

benchmark = @be point_intersections($points, $polygon) seconds=15
write_benchmark_as_csv(benchmark; task="intersects")
