include("utils.jl")

# Read geometries
points = read_points() |> domain
polygon = read_polygon() |> domain

point_intersections(points, polygon) = map(p -> intersects(p, polygon), points)

# Benchmark the point intersection function using the spatial search method
benchmark = @be point_intersections($points, $polygon) seconds=15
write_benchmark_as_csv(benchmark; task="intersects")
