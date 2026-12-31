include("utils.jl")

# Load data
polygon = read_polygon() |> domain

sample_points(polygon) = _sample(polygon, 300_000)

# Benchmark the sampling of points within the polygon
benchmark = @be sample_points($polygon) seconds=15
write_benchmark_as_csv(benchmark; task="sample")
