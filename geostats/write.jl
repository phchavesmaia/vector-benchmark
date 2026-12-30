include("utils.jl")

# Load input outside timing; GeoIO.save writes all 500,000 geometries
# to a real GeoPackage. Reuse a fixed temporary path like geometryops/.
points = read_points()
output = joinpath(tempdir(), "vector-benchmark-geostats.gpkg")

benchmark = @be GeoIO.save($output, $points) seconds=20
write_benchmark_as_csv(benchmark; task="write")
