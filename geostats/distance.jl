include("utils.jl")

points = read_points()[1:5000, :]
const metric = EuclideanDistance()

pairwise_distances(points) = [metric(a, b) for a in points, b in points]

benchmark = @be pairwise_distances($points) seconds=15
write_benchmark_as_csv(benchmark; task="distance")
