# Vector processing benchmarks

This repository contains a collection of vector processing benchmarks for Python, R and Julia packages.

The tests cover common operations: loading and saving a GeoPackage file, sampling points in a polygon, creating buffers, transforming the coordinate reference system (CRS), calculating the distance between points, and intersecting geometries.

All operations use a Cartesian coordinate system except [s2](https://github.com/r-spatial/s2), where calculations are performed on the sphere. For details see [Spherical geometry in sf using s2geometry](https://r-spatial.github.io/sf/articles/sf7.html).

<img src="comparison.png" width="100%"/>

The detailed published results are available at https://kadyb.github.io/vector-benchmark/report.html. The checked-in figure predates the GeoStats contribution and must not be interpreted as including GeoStats results.

For high-performance data frame processing in R, see [data.table](https://grantmcdermott.com/posts/fast-geospatial-datatable-geos/) and [collapse](https://sebkrantz.github.io/collapse/articles/collapse_and_sf.html).

See also the [raster processing benchmarks](https://github.com/kadyb/raster-benchmark).

## Software

**Python**:
- [GeoPandas](https://github.com/geopandas/geopandas)

**R**:
- [sf](https://github.com/r-spatial/sf)
- [terra](https://github.com/rspatial/terra)
- [s2](https://github.com/r-spatial/s2)
- [geos](https://github.com/paleolimbot/geos)

**Julia**:
- [GeometryOps.jl](https://github.com/JuliaGeo/GeometryOps.jl)
- [GeoStats.jl](https://github.com/JuliaEarth/GeoStats.jl) ecosystem (geometry via Meshes.jl, I/O via GeoIO.jl)

## Reproduction

1. Generate datasets by running `Rscript data/points.R` and `Rscript data/polygon.R` from the repository root.
2. Run all benchmarks with `./run_benchmarks.sh` or run one benchmark directly.

```sh
./run_benchmarks.sh
```

```sh
Rscript sf/buffer.R
pixi run python geopandas/buffer.py
julia --project=geostats -e 'using Pkg; Pkg.instantiate()'
julia --project=geostats geostats/validate.jl
julia --project=geostats geostats/buffer.jl
```

See [geostats/README.md](geostats/README.md) for GeoStats-specific correctness checks and important methodology caveats (particularly buffer resolution and sampling strategies).

## Buffer resolution

All active point-buffer benchmarks use a distance of 100 metres and 48 segments per full circle (12 per quadrant for GEOS-based packages). GeoStats uses an explicit regular discretization of the circular boundary instead of the fixed-resolution `Dilate` transform. S2 buffering remains disabled because its spherical cell covering is a different workload. Previously generated buffer runtimes and plots must be regenerated for this resolution.

## Dataset

The dataset is synthetically generated and consists of approximately 500,000 points in a planar coordinate system (EPSG:2180). Input GeoPackage files are generated locally and are not stored in Git.

## Hardware configuration

Original published benchmark hardware:
- CPU: AMD Ryzen 9 5900X @ 3.7 GHz
- RAM: 64 GB
- OS: Ubuntu 22.04.5 LTS
