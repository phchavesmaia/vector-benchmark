include("utils.jl")

# Read the points dataset as a vector, instead of a GeoTable
points = read_points()[1:5000, :] |> domain

# Defines the distance metric to be used for pairwise distance calculations
const metric = EuclideanDistance()

# Defining the function to compute pairwise distances between the points
pairwise_distances(points) = [metric(a, b) for a in points, b in points]

# Benchmarking the pairwise distance computation on the points dataset
benchmark = @be pairwise_distances($points) seconds=15
write_benchmark_as_csv(benchmark; task="distance")
