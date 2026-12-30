include("utils.jl")

points = read_points()
dilation = Dilate(100) # currently uses a 50 segment discretization for the buffer approximation; not 120 as the other packages

buffer_points(points, dilation) = points |> dilation

benchmark = @be buffer_points($points, $dilation) seconds=60
write_benchmark_as_csv(benchmark; task="buffer")
