include("utils.jl")

# Read points into a table format
points = read_points()

# Create the buffer transformation. 
# It currently uses a 50 segment discretization for the buffer approximation.
# The other packages benchmarked use 120 segments, instead.
dilation = Dilate(100) 
buffer_points(points, dilation) = points |> dilation

benchmark = @be buffer_points($points, $dilation) seconds=60
write_benchmark_as_csv(benchmark; task="buffer")
