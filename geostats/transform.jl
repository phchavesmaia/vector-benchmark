include("utils.jl")

# Load data
points = read_points()

# Define the target projection
projection = Proj(EPSG{4326})

reproject_table(table, projection) = table |> projection

# Benchmark the reprojection of the points table to the target projection
benchmark = @be reproject_table($points, $projection) seconds=15
write_benchmark_as_csv(benchmark; task="transform")
