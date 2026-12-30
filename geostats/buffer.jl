include("utils.jl")

# Read points into a table format
points = read_points()

# Create the buffer transformation. 
# It currently uses a 50 segment discretization for the buffer approximation.
# The other packages benchmarked use 120 segments, instead.
dilation = Dilate(100) 

# Defining the function to apply the buffer transformation to the points
buffer_points(points, dilation) = points |> dilation

# Benchmarking the buffer transformation on the points dataset
benchmark = @be buffer_points($points, $dilation) seconds=60
write_benchmark_as_csv(benchmark; task="buffer")
