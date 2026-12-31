using CairoMakie
using MakieTeX
using SwarmMakie
using DelimitedFiles
using Statistics
using Downloads: download

# ------------------------------------------------------------------
# Configuration
# ------------------------------------------------------------------

const ROOT_DIR = dirname(@__DIR__)
const RESULTS_DIR = joinpath(ROOT_DIR, "results")

const PACKAGE_ORDER = [
    "sf",
    "terra",
    "s2",
    "geos",
    "geopandas",
    "geometryops",
    "geostats",
]

const PACKAGE_LANGUAGE = Dict(
    "sf"          => "r",
    "terra"       => "r",
    "s2"          => "r",
    "geos"        => "r",
    "geopandas"   => "python",
    "geometryops" => "julia",
    "geostats"    => "julia",
)

const COLORS = Dict(
    "sf"          => Makie.wong_colors()[2],
    "terra"       => Makie.wong_colors()[1],
    "s2"          => Makie.wong_colors()[6],
    "geos"        => Makie.wong_colors()[4],
    "geopandas"   => Makie.wong_colors()[5],
    "geometryops" => Makie.wong_colors()[3],
    "geostats"    => RGBAf(0.35, 0.18, 0.60, 1),
)

const LOGO_URLS = Dict(
    "julia"  => "https://raw.githubusercontent.com/devicons/devicon/master/icons/julia/julia-plain.svg",
    "r"      => "https://raw.githubusercontent.com/file-icons/icons/master/svg/R.svg",
    "python" => "https://raw.githubusercontent.com/file-icons/MFixx/master/svg/python.svg",
)

# ------------------------------------------------------------------
# Load benchmark results
# ------------------------------------------------------------------

function read_results(dir)
    pattern = r"^(\w+)-(\w+)\.csv$"

    files = filter(
        file -> occursin(pattern, file),
        readdir(dir)
    )

    map(files) do file
        task, package = match(pattern, file).captures

        data, _ = readdlm(
            joinpath(dir, file),
            ';',
            String;
            header=true
        )

        times = parse.(
            Float64,
            replace.(data[:, end], "," => ".")
        )

        isempty(times) && error("No runtimes in $file")

        all(t -> isfinite(t) && t >= 0, times) ||
            error("Invalid runtimes in $file")

        (
            task = String(task),
            package = String(package),
            time = median(times)
        )
    end
end

results = read_results(RESULTS_DIR)

isempty(results) && error("No benchmark results found")

tasks = sort(unique([r.task for r in results]))

packages = filter(
    pkg -> any(r -> r.package == pkg, results),
    PACKAGE_ORDER
)

# ------------------------------------------------------------------
# Individual bar plots
# ------------------------------------------------------------------

function plot_barplots(results, tasks)
    f = Figure(
        size = (800, 1500),
        backgroundcolor = :white
    )

    for (i, task) in enumerate(tasks)
        records = filter(r -> r.task == task, results)

        names = [r.package for r in records]
        times = [r.time for r in records]
        colors = [COLORS[pkg] for pkg in names]

        ax = Axis(
            f[i, 1];
            title = task,
            yticks = (1:length(names), names),
            xlabel = "Median time (s)",
            ylabel = "Package"
        )

        barplot!(
            ax,
            1:length(records),
            times;
            color = colors,
            direction = :x
        )
    end

    f
end

barplots = plot_barplots(results, tasks)

save(
    joinpath(ROOT_DIR, "benchmarks-barplots.png"),
    barplots;
    px_per_unit = 2
)

# ------------------------------------------------------------------
# SVG language markers
# ------------------------------------------------------------------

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

language_svgs = Dict(
    lang => read(download(url), String)
    for (lang, url) in LOGO_URLS
)

language_markers = Dict(
    lang => MakieTeX.SVGDocument(svg)
    for (lang, svg) in language_svgs
)

package_markers = Dict(
    pkg => colored_logo(
        language_svgs[PACKAGE_LANGUAGE[pkg]],
        COLORS[pkg]
    )
    for pkg in packages
)

# ------------------------------------------------------------------
# Summary beeswarm plot
# ------------------------------------------------------------------

function plot_summary(
    results,
    tasks,
    packages,
    package_markers,
    language_markers
)
    task_index = Dict(
        task => i for (i, task) in enumerate(tasks)
    )

    xs = [task_index[r.task] for r in results]
    ys = [r.time for r in results]

    for r in results
        r.time > 0 || error(
            "Non-positive median runtime: $(r.task)-$(r.package)"
        )
    end

    markers = [package_markers[r.package] for r in results]
    colors = [COLORS[r.package] for r in results]

    f, ax, p = beeswarm(
        xs,
        ys;
        marker = markers,
        color = colors,
        markersize = 13,
        axis = (;
            title = "Benchmark vector operations",
            xlabel = "Task",
            ylabel = "Median time (s)",
            xticks = (1:length(tasks), tasks),
            yscale = log10,
            backgroundcolor = :white,
            xgridvisible = false,
            xminorgridvisible = true,
            yminorgridvisible = true,
            yminorticks = IntervalsBetween(5),
            ygridcolor = RGBAf(0, 0, 0, 0.05)
        ),
        figure = (;
            size = (900, 450),
            backgroundcolor = :white
        )
    )

    # Package legend
    package_elements = [
        MarkerElement(
            marker = package_markers[pkg],
            color = COLORS[pkg],
            markersize = 13
        )
        for pkg in packages
    ]

    # Language legend
    language_names = ["R", "Python", "Julia"]

    language_elements = [
        MarkerElement(
            marker = language_markers[lowercase(lang)],
            color = :black,
            markersize = 13
        )
        for lang in language_names
    ]

    Legend(
        f[1, 2],
        [package_elements, language_elements],
        [packages, language_names],
        ["Package", "Language"];
        tellheight = false,
        tellwidth = true,
        gridshalign = :left,
        backgroundcolor = :white
    )

    f
end

summary = plot_summary(
    results,
    tasks,
    packages,
    package_markers,
    language_markers
)

save(
    joinpath(ROOT_DIR, "comparison.png"),
    summary;
    px_per_unit = 2
)