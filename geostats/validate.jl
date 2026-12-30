include("utils.jl")

# Smoke/correctness checks; not timed. Generate input GPKGs with
# Rscript data/points.R and Rscript data/polygon.R first.
points = collect(domain(read_points()))
polygon = read_polygon()
@assert length(points) >= 5000

# Compare against the two source rectangles, independently of Meshes'
# polygon intersection implementation. The sampled points are random
# and should not lie on the exact rectangle boundaries.
function in_source_rectangles(p)
    c = coords(p)
    x, y = ustrip(c.x), ustrip(c.y)
    (388700 <= x <= 649200 && 161500 <= y <= 744700) ||
    (188600 <= x <= 842500 && 350600 <= y <= 550900)
end
@assert all(intersects(p, polygon) == in_source_rectangles(p) for p in points[1:2000])

d = EuclideanDistance()
@assert iszero(d(points[1], points[1]))
@assert d(points[1], points[2]) >= zero(d(points[1], points[2]))

sampled = collect(sample(polygon, HomogeneousSampling(1000)))
@assert length(sampled) == 1000
@assert all(p -> intersects(p, polygon), sampled)

buffer = Dilate(100)(points[1])
@assert area(buffer) > zero(area(buffer))

small = georef(nothing, points[1:10])
projected = small |> Proj(EPSG{4326})
@assert nelements(domain(projected)) == 10
@assert crs(domain(projected)) != crs(domain(small))

mktempdir() do dir
    path = joinpath(dir, "roundtrip.gpkg")
    GeoIO.save(path, small)
    loaded = GeoIO.load(path; repair=false)
    @assert nelements(domain(loaded)) == 10
end

println("GeoStats smoke checks passed.")
