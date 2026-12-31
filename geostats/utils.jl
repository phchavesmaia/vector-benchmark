using GeoStats
using GeoIO
using Chairmarks
using DelimitedFiles

const DATA_DIR = joinpath(dirname(@__DIR__), "data")

# keeping geometry conversion outside measured sections
read_points() = GeoIO.load(joinpath(DATA_DIR, "points.gpkg"); repair=false)
read_polygon() = GeoIO.load(joinpath(DATA_DIR, "polygon.gpkg"); repair=false)

# Create a `sample` function in the vein of the Python function (used in sample.py)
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

"""
    write_benchmark_as_csv(benchmark; task)

Record raw Chairmarks samples using the same CSV layout of geometryops/.
"""
function write_benchmark_as_csv(benchmark::Chairmarks.Benchmark; task, package="geostats")
    times = getproperty.(benchmark.samples, :time)
    rows = map(times) do time
        [task, package, replace(string(round(time; digits=4)), "." => ",")]
    end
    mkpath(joinpath(dirname(@__DIR__), "results"))
    DelimitedFiles.writedlm(
        joinpath(dirname(@__DIR__), "results", "$task-$package.csv"),
        permutedims(hcat(["task", "package", "time"], rows...)),
        ';'
    )
end
