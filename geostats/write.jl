include("utils.jl")

# Load input points outside timing
points = read_points()

# Define output path
output = joinpath(tempdir(), "vector-benchmark-geostats.gpkg")

# Benchmark writing the points to the output GeoPackage
benchmark = @be GeoIO.save($output, $points) seconds=20
write_benchmark_as_csv(benchmark; task="write")
