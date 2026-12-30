include("utils.jl")

# Exclude GeoIO's default optional geometry repair so the measured
# workload is parsing/constructing a GeoTable from GeoPackage.
path = joinpath(DATA_DIR, "points.gpkg")

benchmark = @be GeoIO.load($path; repair=false) seconds=15
write_benchmark_as_csv(benchmark; task="load")
