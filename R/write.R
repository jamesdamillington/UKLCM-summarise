# Explicit file writers. Analytical functions elsewhere return objects; only
# the functions here write to disk. Each returns the path it wrote, so it can
# be tracked as a file output in a pipeline.

# Write a zone-level table (e.g. class fractions per LSOA) to CSV,
# creating the output directory if needed.
write_zone_table <- function(zone_table, path) {
  if (inherits(zone_table, "sf")) {
    stop("zone_table is an sf object; drop geometry before writing to CSV.")
  }

  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  zone_table |> readr::write_csv(path)
  path
}

# Write a raster as an internally tiled, compressed GeoTIFF.
#
# The UKCEH LCM distribution is stored in single-row strips, which makes
# reading small windows (per-zone extraction, cropping around a zone) slow.
# 256x256 tiles allow fast windowed reads. Layer names are kept in the file.
#
# The defaults (unsigned 8-bit integers, 0 as NoData) match the LCM source
# files and suit class codes and the 0-100 confidence bands. Other layers
# need other settings: 0/1 masks need a NoData value other than 0 (e.g.
# NAflag = 255), and distances need datatype = "FLT4S" (NAflag = NA keeps
# terra's float default; Inf is stored as Inf).
write_tiled_raster <- function(raster, path, datatype = "INT1U", NAflag = 0,
                               overwrite = TRUE) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)

  raster |>
    terra::writeRaster(
      path,
      datatype = datatype,
      NAflag = NAflag,
      gdal = c("TILED=YES", "BLOCKXSIZE=256", "BLOCKYSIZE=256", "COMPRESS=DEFLATE"),
      overwrite = overwrite
    )
  path
}
