include("utils.jl")

# Same first 5,000 input points and full 5,000 x 5,000 materialized
# pairwise matrix as geometryops/distance.jl.
points = collect(domain(read_points()))[1:5000]
const metric = EuclideanDistance()

pairwise_distances(points) = [metric(a, b) for a in points, b in points]

benchmark = @be pairwise_distances($points) seconds=15
write_benchmark_as_csv(benchmark; task="distance")
