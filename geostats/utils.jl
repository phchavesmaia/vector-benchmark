using GeoStats
using GeoIO
using Chairmarks
using DelimitedFiles

const DATA_DIR = joinpath(dirname(@__DIR__), "data")

# keeping geometry conversion outside measured sections
read_points() = GeoIO.load(joinpath(DATA_DIR, "points.gpkg"); repair=false)
read_polygon() = only(domain(GeoIO.load(joinpath(DATA_DIR, "polygon.gpkg"); repair=false)))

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
