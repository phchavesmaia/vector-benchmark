include("utils.jl")

# Load data
polygon = read_polygon() |> domain

# Create a `sample` function in the vein of the Python function
function _sample(polygon, size)
    box = boundingbox(polygon)
    pmin, pmax = extrema(box)

    xmin, ymin = to(pmin)
    xmax, ymax = to(pmax)

    map(1:size) do _
        while true
            x = xmin + (xmax - xmin) * rand()
            y = ymin + (ymax - ymin) * rand()
            point = Point(x, y)
            if point ∈ polygon
                return point
            end
        end
    end
end

sample_points(polygon) = _sample(polygon, 300_000)

# Benchmark the sampling of points within the polygon
benchmark = @be sample_points($polygon) seconds=15
write_benchmark_as_csv(benchmark; task="sample")
