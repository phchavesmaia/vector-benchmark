include("utils.jl")

# Read the same projected points into a GeoTable.
points = read_points()

# A planar point buffer with 12 segments per quadrant (48 per circle).
# Dilate uses a fixed default discretization, so explicitly discretize
# the circular boundary to match the GEOS-based benchmarks.
function buffer_point(point, distance, discretization)
    circle = boundary(Ball(point, distance))
    Pgon(vertices(discretize(circle, discretization)))
end

function buffer_points(points, distance, discretization)
    polygons = [buffer_point(p, distance, discretization) for p in domain(points)]
    georef(values(points), polygons)
end

distance = 100
discretization = RegularDiscretization(48)

# Check geometry count, polygon resolution and CRS outside the timed workload.
p = first(domain(points))
polygon = buffer_point(p, distance, discretization)
@assert nvertices(polygon) == 48
@assert crs(polygon) == crs(p)
@assert area(polygon) > zero(area(polygon))

benchmark = @be buffer_points($points, $distance, $discretization) seconds=60
write_benchmark_as_csv(benchmark; task="buffer")
