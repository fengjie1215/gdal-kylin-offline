import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

import org.gdal.gdal.Dataset;
import org.gdal.gdal.Driver;
import org.gdal.gdal.gdal;
import org.gdal.gdalconst.gdalconstConstants;
import org.gdal.osr.CoordinateTransformation;
import org.gdal.osr.SpatialReference;
import org.gdal.osr.osrConstants;

/** Offline smoke test using four synthetic pixels and one known coordinate. */
public final class GdalSmoke {
    private static void require(boolean condition, String message) {
        if (!condition) {
            throw new IllegalStateException(message);
        }
    }

    public static void main(String[] args) throws Exception {
        gdal.UseExceptions();
        gdal.AllRegister();
        String version = gdal.VersionInfo("RELEASE_NAME");
        require("3.5.0".equals(version), "Unexpected GDAL version: " + version);
        System.out.println("GDAL JNI " + version);
        testProjection();
        Path dir = Files.createTempDirectory("gdal-java-");
        Path file = dir.resolve("pixels.tif");
        try {
            testRaster(file.toString());
        } finally {
            Files.deleteIfExists(file);
            Files.deleteIfExists(dir);
        }
    }

    private static void testProjection() {
        SpatialReference source = new SpatialReference();
        SpatialReference target = new SpatialReference();
        try {
            require(source.ImportFromEPSG(4326) == 0 && target.ImportFromEPSG(3857) == 0,
                    "EPSG lookup failed. Check proj.db");
            // GDAL 3 respects EPSG axis order by default. Here x is longitude.
            source.SetAxisMappingStrategy(osrConstants.OAMS_TRADITIONAL_GIS_ORDER);
            target.SetAxisMappingStrategy(osrConstants.OAMS_TRADITIONAL_GIS_ORDER);
            CoordinateTransformation transform = new CoordinateTransformation(source, target);
            try {
                double[] xy = transform.TransformPoint(1.0, 2.0);
                require(Math.abs(xy[0] - 111319.490793) < 0.02
                        && Math.abs(xy[1] - 222684.208506) < 0.02,
                        "Unexpected EPSG:3857 result: " + Arrays.toString(xy));
                System.out.println("EPSG:3857 " + Arrays.toString(xy));
            } finally {
                transform.delete();
            }
        } finally {
            target.delete();
            source.delete();
        }
    }

    private static void testRaster(String path) {
        Driver gtiff = gdal.GetDriverByName("GTiff");
        require(gtiff != null, "Missing GTiff driver");
        byte[] pixels = {3, 7, 11, 19};
        Dataset out = gtiff.Create(path, 2, 2, 1, gdalconstConstants.GDT_Byte);
        require(out != null, "Cannot create GeoTIFF");
        try {
            require(out.GetRasterBand(1).WriteRaster(0, 0, 2, 2, pixels) == 0, "WriteRaster failed");
        } finally {
            out.delete();
        }
        Dataset in = gdal.Open(path, gdalconstConstants.GA_ReadOnly);
        require(in != null, "Cannot reopen GeoTIFF");
        try {
            require(in.GetRasterXSize() == 2 && in.GetRasterYSize() == 2, "Unexpected raster size");
            byte[] actual = new byte[4];
            require(in.GetRasterBand(1).ReadRaster(0, 0, 2, 2, actual) == 0, "ReadRaster failed");
            require(Arrays.equals(actual, pixels), "Pixel mismatch");
            System.out.println("GeoTIFF 2x2 " + Arrays.toString(actual));
        } finally {
            in.delete();
        }
    }
}
