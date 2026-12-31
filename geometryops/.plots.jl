using CairoMakie, DelimitedFiles, Statistics

results_path = joinpath(dirname(@__DIR__), "results")
results_files = readdir(results_path; join = false)
regex = r"(\w+)-(\w+).csv"
regex_matches = match.(regex, results_files)
results = map(regex_matches) do match
    task, package = match.captures

    data, header = DelimitedFiles.readdlm(
        joinpath(results_path, "$task-$package.csv"),
        ';',
        String;
        header=true
    )

    times = parse.(Float64, replace.(data[:, end], "," => "."))

    (task, package, times)
end

m1 = regex_matches[1]
task, package = m1.captures
data = DelimitedFiles.readdlm(joinpath(results_path, "$task-$package.csv"), ';', header = true)
data[1][:, end]


f = Figure()

for (idx, task) in enumerate(unique(first.(results)))
    records = filter(r -> r[1] == task, results)
    colors = fill(Makie.wong_colors()[1], length(records))
    records_ind = findfirst(==("geometryops"), getindex.(records, 2))
    if !isnothing(records_ind)
        println("Found GeometryOps for $task, coloring it")
        colors[findfirst(==("geometryops"), getindex.(records, 2))] = Makie.wong_colors()[3]
    end
    a, p = barplot(f[idx, 1],
        1:length(records), 
        Statistics.median.(last.(records)); 
        color = colors,
        direction = :x, 
        axis = (; 
            title = task, 
            yticks = (1:length(records), getindex.(records, 2)),
            ylabel = "Package",
            xlabel = "Median time (s)",
        )
    )
end

resize!(f, 800, 1500)
f
save("benchmarks-barplots.png", f; px_per_unit=2)

# summary plot


using MakieTeX

language_svgs = Dict(
    "julia" => read(download(
        "https://raw.githubusercontent.com/devicons/devicon/master/icons/julia/julia-plain.svg"
    ), String),
    "r" => read(download(
        "https://raw.githubusercontent.com/file-icons/icons/master/svg/R.svg"
    ), String),
    "python" => read(download(
        "https://raw.githubusercontent.com/file-icons/MFixx/master/svg/python.svg"
    ), String),
)

language_marker_dict = Dict(
    lang => MakieTeX.SVGDocument(svg)
    for (lang, svg) in language_svgs
)

# create a map from package name to marker
package_language = Dict(
    "sf" => "r",
    "s2" => "r",
    "terra" => "r",
    "geos" => "r",
    "geopandas" => "python",
    "geometryops" => "julia",
    "geostats" => "julia",
)

function colored_logo(svg, color)
    hex = join(
        string(round(Int, 255 * v); base=16, pad=2)
        for v in (color.r, color.g, color.b)
    )

    svg = replace(
        svg,
        "<path" => "<path fill=\"#$hex\"",
        "<circle" => "<circle fill=\"#$hex\""
    )

    MakieTeX.SVGDocument(svg)
end

# package name to color
color_map = Dict(
    # R packages
    "sf" => Makie.wong_colors()[2],
    "s2" => Makie.wong_colors()[6],
    "terra" => Makie.wong_colors()[1],
    "geos" => Makie.wong_colors()[4],
    # Python package
    "geopandas" => Makie.wong_colors()[5],
    # Julia package
    "geometryops" => Makie.wong_colors()[3],
    "geostats" => Makie.wong_colors()[7],
)

marker_map = Dict(
    pkg => colored_logo(language_svgs[lang], color_map[pkg])
    for (pkg, lang) in package_language
)

result_tasks = getindex.(results, 1) .|> string
result_pkgs  = getindex.(results, 2) .|> string
result_times = Statistics.median.(getindex.(results, 3))

using SwarmMakie # for beeswarm plots and dodging

using CategoricalArrays
using Makie: RGBA

ca = CategoricalArray(result_tasks)

group_marker = [MarkerElement(; color = color_map[package], marker = marker_map[package], markersize = 12) for package in keys(marker_map)]
names_marker = collect(keys(marker_map))
lang_markers = ["R" => language_marker_dict["r"], "Python" => language_marker_dict["python"], "Julia" => language_marker_dict["julia"]]
group_package = [MarkerElement(; marker, markersize = 12, color = :black) for (lang, marker) in lang_markers]
names_package = first.(lang_markers)

f, a, p = beeswarm(
    ca.refs, result_times;
    marker = getindex.((marker_map,), result_pkgs), 
    color = getindex.((color_map,), result_pkgs),
    markersize = 10,
    axis = (;
        xticks = (1:length(ca.pool.levels), ca.pool.levels),
        xlabel = "Task",
        ylabel = "Median time (s)",
        yscale = log10,
        title = "Benchmark vector operations",
        xgridvisible = false,
        xminorgridvisible = true,
        yminorgridvisible = true,
        yminorticks = IntervalsBetween(5),
        ygridcolor = RGBA{Float32}(0.0f0,0.0f0,0.0f0,0.05f0),
    ),
    figure = (; backgroundcolor = RGBAf(1, 1, 1, 0))
)
leg = Legend(
    f[1, 2],
    [group_marker, group_package],
    [names_marker, names_package],
    ["Package", "Language"],
    tellheight = false,
    tellwidth = true,
    gridshalign = :left,
)
resize!(f, 650, 450)
f.scene.backgroundcolor[] = RGBAf(1, 1, 1, 1)
a.backgroundcolor[] = RGBAf(1, 1, 1, 1)
leg.backgroundcolor[] = RGBAf(1, 1, 1, 1)

p.markersize[] = 13
f
save("comparison.png", f; px_per_unit=2)