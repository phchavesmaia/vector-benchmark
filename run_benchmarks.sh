#!/bin/bash
set -e

R_packages=(sf terra s2 geos)
#R_packages=()
Python_packages=(geopandas)
Julia_packages=(geometryops geostats)

mkdir -p results

# run R benchmarks
for i in "${R_packages[@]}"
do
  for path in "${i}"/*
  do
    echo "$path"
    Rscript "$path"
  done
done

# run Python benchmarks
for i in "${Python_packages[@]}"
do
  for path in "${i}"/*
  do
    echo "$path"
    pixi run python "$path"
  done
done

# run Julia benchmarks, each in its own project environment
for i in "${Julia_packages[@]}"
do
  julia --project="./$i" -e 'using Pkg; Pkg.instantiate()'
  for task in buffer distance intersects load sample transform write
  do
    path="$i/$task.jl"
    echo "$path"
    julia --project="./$i" "$path"
  done
done
