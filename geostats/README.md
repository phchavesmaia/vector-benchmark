# GeoStats.jl vector benchmarks

This implementation adds the **GeoStats.jl ecosystem** as one participant in
[kadyb/vector-benchmark](https://github.com/kadyb/vector-benchmark). Core
computational geometry is provided by **Meshes.jl** (reexported from GeoStats);
**GeoTables.jl** represents geospatial tables, **CoordRefSystems.jl** performs
coordinate transformations, and **GeoIO.jl** reads/writes GeoPackage files.

The seven task names, input files, input sizes, durations, and output CSV
schema follow the existing `geometryops/` benchmarks. Geometry construction,
data loading (outside the `load` task), and preparation are performed before
timing. Output work is materialized rather than timing a lazy iterator.

| Task | GeoStats API | Workload |
| --- | --- | --- |
| distance | `EuclideanDistance()` | Full 5,000 × 5,000 distance matrix |
| intersects | `intersects` | 500,000 point–polygon predicates |
| sample | `sample(..., HomogeneousSampling(300_000))` | 300,000 generated polygon points |
| buffer | `Dilate(100)` | 500,000 point buffers at 100 m |
| transform | `Proj(EPSG{4326})` | Reproject full GeoTable from EPSG:2180 |
| load | `GeoIO.load(...; repair=false)` | Read points GeoPackage |
| write | `GeoIO.save` | Write complete points GeoTable |

## Running

From the repository root, generate the datasets using the existing R scripts:

```sh
Rscript data/points.R
Rscript data/polygon.R
julia --project=geostats -e 'using Pkg; Pkg.instantiate()'
julia --project=geostats geostats/validate.jl
mkdir -p results
julia --project=geostats geostats/distance.jl
```

The repository's `run_benchmarks.sh` runs all tasks.

## Methodological caveats

* **Buffer polygon resolution:** GeometryOps uses GEOS with `quadsegs=30`
  (120 segments per circular buffer). Meshes' `Dilate` uses its own
  polygonal approximation. The shapes are not guaranteed to contain the
  same number of vertices. Verify output complexity before interpreting
  relative buffer times.
* **Sampling algorithms:** Meshes' native homogeneous sampler and
  GeometryOps' rejection sampler are different algorithms. Both aim to
  produce 300,000 uniformly distributed points within the polygon,
  but their output types and algorithmic costs differ.
* **Coordinate units:** GeoStats/Meshes retains coordinate reference
  systems and physical units. Distance matrices contain lengths,
  rather than plain floating-point values.
* **GeoPackage loading:** GeoIO performs optional geometry repair by
  default. The `load` workload explicitly disables it to avoid
  measuring an extra validation/repair stage absent from competing
  load tasks.
* **Intersects semantics:** This task tests individual point–polygon
  predicates and materializes the Boolean output; it does not use a
  spatial index. Some other implementations (notably GeoPandas)
  measure spatial-index queries instead.
* **Timing comparability:** Chairmarks' 15/20/60-second budgets are
  preserved, but benchmark results should be generated on the same
  machine with equivalent thread settings. `results/` is not committed.

Run `validate.jl` before generating publishable results. It checks the
point-in-union predicate against the two source rectangles, sampling
containment, distance and buffer sanity, CRS change, and GeoPackage round-trip.
