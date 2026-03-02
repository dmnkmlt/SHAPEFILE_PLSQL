create or replace package shapefile_util_pkg
as

    g_tol number := 0.00005;
    g_srid pls_integer := 3765;
    g_little_endian pls_integer := 1;
    g_big_endian pls_integer := 2;
    
    function get_shapefile(
        p_shapefile in blob)
    return dmiletic.shapefile;

    -- shapefile header
    function get_shapefile_header(
        p_shapefile in blob)
    return dmiletic.shapefile_header;

    -- shapefile record headers
    function get_shapefile_record_header(
        p_shapefile in blob,
        p_offset in pls_integer)
    return dmiletic.shapefile_record_header;

    function get_shapefile_record_header(
        p_record_header_blob in blob)
    return dmiletic.shapefile_record_header;

    -- shapefile records
    function get_shapefile_record(
        p_shapefile in blob,
        p_offset in pls_integer)
    return dmiletic.shapefile_record;
    
    function get_shapefile_record(
        p_record_blob in blob)
    return dmiletic.shapefile_record;

    -- null records
    function get_null_record
    return dmiletic.shapefile_record;
    
    -- point records
    function get_point_record(
        p_shapefile in blob,
        p_offset in pls_integer
        )
    return dmiletic.shapefile_record;

    function get_point_record(
        p_record_blob in blob)
    return dmiletic.shapefile_record;
    
    
    -- multipoint records
    function get_multipoint_record(
        p_shapefile in blob,
        p_offset in pls_integer
        )
    return dmiletic.shapefile_record;

    function get_multipoint_record(
        p_record_blob in blob)
    return dmiletic.shapefile_record;
    
    
    -- polyline records
    function get_polyline_record(
        p_shapefile in blob,
        p_offset in pls_integer
        )
    return dmiletic.shapefile_record;

    function get_polyline_record(
        p_record_blob in blob)
    return dmiletic.shapefile_record;
    
    
    -- polygon records
    function get_polygon_record(
        p_shapefile in blob,
        p_offset in pls_integer
        )
    return dmiletic.shapefile_record;

    function get_polygon_record(
        p_record_blob in blob)
    return dmiletic.shapefile_record;
    
    
    
    -- shp2sdo
    function shapefile_to_sdo_geometry_set(
        p_shapefile in blob)
    return dmiletic.sdo_geometry_set;
    
    function shapefile_to_sdo_geometry_set(
        p_shapefile in dmiletic.shapefile)
    return dmiletic.sdo_geometry_set;
    
    function shapefile_record_to_sdo_geometry(
        p_record in dmiletic.shapefile_record)
    return sdo_geometry;
    
    -- sdo2shp
    function sdo_geometry_set_to_shapefile(
        p_geoms in dmiletic.sdo_geometry_set)
    return dmiletic.shapefile;
    
    function sdo_geometry_to_shapefile_record(
        p_geom_sdo in mdsys.sdo_geometry)
    return dmiletic.shapefile_record;
    
    function sdo_geometry_to_bounding_box(
        p_geom_sdo in mdsys.sdo_geometry)
    return dmiletic.bounding_box;
    
    function sdo_elem_info_to_record_parts(
        p_sdo_elem_info in mdsys.sdo_elem_info_array)
    return dmiletic.record_parts;
    
    function sdo_ordinates_to_record_points(
        p_sdo_ordinates in mdsys.sdo_ordinate_array)
    return dmiletic.record_points;
    
    
    -- logging
    procedure log(
        p_msg in varchar2);

end shapefile_util_pkg;