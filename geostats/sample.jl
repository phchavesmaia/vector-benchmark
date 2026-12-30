include("utils.jl")

# Produce 300,000 fully materialized points from the same polygon.
# Meshes.HomogeneousSampling is a native area-based sampler; its
# algorithm differs from GeometryOps' rejection sampler.
polygon = read_polygon()
method = HomogeneousSampling(300_000)

sample_points(polygon, method) = collect(sample(polygon, method))

benchmark = @be sample_points($polygon, $method) seconds=15
write_benchmark_as_csv(benchmark; task="sample")
