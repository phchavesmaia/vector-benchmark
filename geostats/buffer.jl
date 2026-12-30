include("utils.jl")

# Same 500,000 points and 100-metre radius.
# Meshes.Dilate returns polygonal buffers, but its polygonal
# approximation is not configurable to GEOS quadsegs=30 here.
# See README.md before interpreting cross-package timings.
points = collect(domain(read_points()))
dilation = Dilate(100)

buffer_points(points, dilation) = map(dilation, points)

benchmark = @be buffer_points($points, $dilation) seconds=60
write_benchmark_as_csv(benchmark; task="buffer")
