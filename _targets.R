# Pipeline: LCM raster -> land cover composition per zone.
#
# Run from the project root:
#   targets::tar_make()               # build (only out-of-date steps rerun)
#   targets::tar_read(zone_composition)
#   targets::tar_visnetwork()         # dependency graph
#
# To build a run other than the config's default_run:
#   Sys.setenv(RUI_RUN = "run_name"); targets::tar_make()
#
# Current stage: aspatial composition of each zone, plus the first
# wall-to-wall neighbourhood layers (masks, surface-spread and straight-line
# distances). Patches, focal share, edge length and zone summaries of these
# layers come later.

library(targets)

tar_option_set(
  packages = c("terra", "sf", "exactextractr", "dplyr", "purrr")
)

tar_source("R")

# Which run to build. targets tracks this global, so changing it invalidates
# downstream targets. All runs share one _targets/ store for now; building
# several years/regions side by side (Phase 2) would use tar_map() from the
# tarchetypes package (not currently a dependency).
selected_run <- Sys.getenv("RUI_RUN", unset = "") |>
  (\(x) if (x == "") NULL else x)()

list(
  # ---- Configuration ---------------------------------------------------------
  tar_target(config_file, "config/config.yml", format = "file"),
  tar_target(run_config, read_run_config(config_file, run = selected_run)),
  tar_target(zone_id_field, run_config$zone_id_field),
  tar_target(class_codes, lcm_class_table(run_config$lcm_scheme)$class_code),
  tar_target(
    class_groups,
    run_config$class_groups |> validate_class_groups(class_codes)
  ),
  tar_target(
    composite_groups,
    run_config$composite_groups |> expand_composite_groups(class_groups)
  ),

  # ---- Inputs ----------------------------------------------------------------
  # format = "file" makes targets rerun downstream steps if the file changes.
  # For the shapefile only the .shp is tracked; edits to sidecar files alone
  # (.dbf, .prj) will not trigger a rebuild.
  tar_target(lcm_source_file, run_config$lcm_path, format = "file"),

  # Output folders as their own targets. A target that used run_config
  # directly would rerun whenever any setting in it changed; these strings
  # change only if derived_dir or run_name do, so downstream steps are not
  # invalidated by unrelated config edits.
  tar_target(run_derived_dir, file.path(run_config$derived_dir, run_config$run_name)),
  tar_target(neighbourhood_dir, file.path(run_derived_dir, "neighbourhood")),
  tar_target(zones_source_file, run_config$zones_path, format = "file"),

  # One-off conversion of the strip-organised source raster to a tiled copy.
  tar_target(
    lcm_file,
    read_lcm(lcm_source_file) |>
      write_tiled_raster(file.path(run_derived_dir, "lcm_tiled.tif")),
    format = "file"
  ),
  tar_target(zones, read_zones(zones_source_file, zone_id_field)),

  # ---- Zonal composition -----------------------------------------------------
  # SpatRasters hold pointers to external memory and cannot be saved as targets,
  # so each step reads the raster from file.
  tar_target(
    class_fractions,
    read_lcm(lcm_file)[["class"]] |>
      zonal_class_fractions(zones, zone_id_field, class_codes)
  ),
  tar_target(
    zone_confidence,
    read_lcm(lcm_file) |>
      zonal_confidence_summary(zones, zone_id_field)
  ),
  tar_target(
    group_fractions,
    class_fractions |>
      summarise_class_groups(class_groups, zone_id_field, prefix = "grp_")
  ),
  tar_target(
    composite_fractions,
    class_fractions |>
      summarise_class_groups(composite_groups, zone_id_field, prefix = "cmp_")
  ),
  tar_target(
    zone_composition,
    list(class_fractions, group_fractions, composite_fractions, zone_confidence) |>
      purrr::reduce(dplyr::left_join, by = zone_id_field)
  ),

  # ---- Neighbourhood layers --------------------------------------------------
  # Wall-to-wall per-cell layers, one multi-layer GeoTIFF per target with
  # layers named after the class set. Split so that editing ember sets does
  # not rerun the (slow) surface distances, and vice versa.
  # neighbourhood_sets reruns on any config change (it reads run_config), but
  # it is cheap. Each mask then depends on its own slice, so editing ember
  # sets leaves the base and vegetation masks, and so the surface distances,
  # untouched: a target whose value is unchanged does not invalidate the
  # steps that use it.
  tar_target(
    neighbourhood_sets,
    run_config$neighbourhood |>
      neighbourhood_class_sets(class_groups, composite_groups)
  ),
  tar_target(base_sets, neighbourhood_sets[c("built", "barrier")]),
  tar_target(vegetation_sets, neighbourhood_sets$vegetation),
  tar_target(ember_sets, neighbourhood_sets$ember),
  # Masks are 0/1 with NoData, so 255 (not 0) is the file's NoData value.
  tar_target(
    base_mask_file,
    read_lcm(lcm_file)[["class"]] |>
      class_masks(base_sets) |>
      write_tiled_raster(file.path(neighbourhood_dir, "masks_base.tif"), NAflag = 255),
    format = "file"
  ),
  tar_target(
    vegetation_mask_file,
    read_lcm(lcm_file)[["class"]] |>
      class_masks(vegetation_sets) |>
      write_tiled_raster(file.path(neighbourhood_dir, "masks_vegetation.tif"),
                         NAflag = 255),
    format = "file"
  ),
  tar_target(
    ember_mask_file,
    read_lcm(lcm_file)[["class"]] |>
      class_masks(ember_sets) |>
      write_tiled_raster(file.path(neighbourhood_dir, "masks_ember.tif"), NAflag = 255),
    format = "file"
  ),
  # Surface-spread distance (m) to each vegetation composite, around barriers
  # (water, rock and sediment).
  tar_target(
    vegetation_surface_distance_file,
    terra::rast(vegetation_mask_file) |>
      surface_distances(barrier_mask = terra::rast(base_mask_file)[["barrier"]]) |>
      write_tiled_raster(file.path(neighbourhood_dir, "surface_distance_vegetation.tif"),
                         datatype = "FLT4S", NAflag = NA),
    format = "file"
  ),
  # Straight-line distance (m) to each ember-producing set, ignoring water.
  tar_target(
    ember_straight_distance_file,
    terra::rast(ember_mask_file) |>
      straight_distances() |>
      write_tiled_raster(file.path(neighbourhood_dir, "straight_distance_ember.tif"),
                         datatype = "FLT4S", NAflag = NA),
    format = "file"
  ),

  # ---- Outputs ---------------------------------------------------------------
  tar_target(
    zone_composition_csv,
    zone_composition |>
      write_zone_table(
        file.path(run_config$output_dir, run_config$run_name, "zone_composition.csv")
      ),
    format = "file"
  )
)
