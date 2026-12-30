include("utils.jl")

# Transform the complete GeoTable, not only raw geometry coordinates,
# from the file's EPSG:2180 CRS to EPSG:4326.
points = read_points()
projection = Proj(EPSG{4326})

benchmark = @be $points |> $projection seconds=15
write_benchmark_as_csv(benchmark; task="transform")
