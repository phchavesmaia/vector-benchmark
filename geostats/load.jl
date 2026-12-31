include("utils.jl")

# Set path
path = joinpath(DATA_DIR, "points.gpkg")

# Benchmark loading the GeoPackage without geometry repair
benchmark = @be GeoIO.load($path; repair=false) seconds=15
write_benchmark_as_csv(benchmark; task="load")
