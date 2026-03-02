create or replace package body shapefile_util_pkg
as


    function get_shapefile(
        p_shapefile in blob)
    return dmiletic.shapefile
    is
        v_shapefile dmiletic.shapefile;
        
        v_shapefile_header dmiletic.shapefile_header;
        v_shapefile_record_header_set dmiletic.shapefile_record_header_set;
        v_shapefile_record_set dmiletic.shapefile_record_set;
        
        v_blob_length pls_integer;
        v_pos pls_integer := 101;
        
        v_curr_record_header dmiletic.shapefile_record_header;
        v_curr_record dmiletic.shapefile_record;
    begin
    
        v_blob_length := dbms_lob.getlength(p_shapefile);
        
        v_shapefile_header := dmiletic.shapefile_util_pkg.get_shapefile_header(p_shapefile);
        
        v_shapefile_record_header_set := dmiletic.shapefile_record_header_set();
        v_shapefile_record_set := dmiletic.shapefile_record_set();
        
        while v_pos < v_blob_length
        loop
        
            v_curr_record_header := dmiletic.shapefile_util_pkg.get_shapefile_record_header(p_shapefile, v_pos);
        
            v_shapefile_record_header_set.extend();
            v_shapefile_record_header_set(v_shapefile_record_header_set.last) := v_curr_record_header;
            
            v_pos := v_pos + 8;
            
            v_curr_record := dmiletic.shapefile_util_pkg.get_shapefile_record(p_shapefile, v_pos);
            
            v_shapefile_record_set.extend();
            v_shapefile_record_set(v_shapefile_record_set.last) := v_curr_record;
            
            v_pos := v_pos + v_curr_record_header.record_length * 2;
        
        end loop;
        
        v_shapefile := dmiletic.shapefile(v_shapefile_header, v_shapefile_record_header_set, v_shapefile_record_set);
        
        return v_shapefile;
    
    end get_shapefile;




    function get_shapefile_header(
        p_shapefile in blob)
    return dmiletic.shapefile_header
    is
        
        v_file_code integer;
        v_v1 integer;
        v_v2 integer;
        v_v3 integer;
        v_v4 integer;
        v_v5 integer;
        v_length integer;
        v_version integer;
        v_shape_type integer;
        v_minx number;
        v_miny number;
        v_maxx number;
        v_maxy number;
        v_minz number;
        v_maxz number;
        v_minm number;
        v_maxm number;        

        v_shapefile_header dmiletic.shapefile_header;

    begin

        v_file_code := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, 1), g_little_endian);
        
        v_v1 := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, 5), g_little_endian);
        v_v2 := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, 9), g_little_endian);
        v_v3 := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, 13), g_little_endian);
        v_v4 := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, 17), g_little_endian);
        v_v5 := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, 21), g_little_endian);
        
        v_length := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, 25), g_little_endian);
        v_version := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, 29), g_big_endian);
        v_shape_type := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, 33), g_big_endian);
        
        v_minx := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, 37), g_big_endian);
        v_miny := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, 45), g_big_endian);
        v_maxx := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, 53), g_big_endian);
        v_maxy := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, 61), g_big_endian);
        
        v_minz := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, 69), g_big_endian);
        v_maxz := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, 77), g_big_endian);
        
        v_minm := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, 85), g_big_endian);
        v_maxm := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, 93), g_big_endian);

        v_shapefile_header := dmiletic.shapefile_header (
            v_file_code,
            v_v1,
            v_v2,
            v_v3,
            v_v4,
            v_v5,
            v_length,
            v_version,
            v_shape_type,
            v_minx,
            v_miny,
            v_maxx,
            v_maxy,
            v_minz,
            v_maxz,
            v_minm,
            v_maxm
            );

        return v_shapefile_header;

    end get_shapefile_header;



    function get_shapefile_record_header(
        p_shapefile in blob,
        p_offset in pls_integer)
    return dmiletic.shapefile_record_header
    is
        v_record_number integer;
        v_record_length integer;

        v_shapefile_record_header dmiletic.shapefile_record_header;
    begin

        v_record_number := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset), g_little_endian);
        v_record_length := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset + 4), g_little_endian);

        v_shapefile_record_header := dmiletic.shapefile_record_header(
            v_record_number,
            v_record_length
            );

        return v_shapefile_record_header;

    end get_shapefile_record_header;



    function get_shapefile_record_header(
        p_record_header_blob in blob
        )
    return dmiletic.shapefile_record_header
    is
        v_shapefile_record_header dmiletic.shapefile_record_header;
    begin

        v_shapefile_record_header := dmiletic.shapefile_util_pkg.get_shapefile_record_header(p_record_header_blob, 1);

        return v_shapefile_record_header;

    end get_shapefile_record_header;



    function get_shapefile_record(
        p_shapefile in blob,
        p_offset in pls_integer
        )
    return dmiletic.shapefile_record
    is

        v_shape_type integer;

        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_shape_type := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset), g_big_endian);
        
        -- dbms_output.put_line('v_shape_type: ' || v_shape_type);

        if v_shape_type = 0 -- null type
        then
            v_shapefile_record := dmiletic.shapefile_util_pkg.get_null_record;
        elsif v_shape_type = 1 -- point type
        then
            v_shapefile_record := dmiletic.shapefile_util_pkg.get_point_record(p_shapefile, p_offset);
        elsif v_shape_type = 3 -- polyline type
        then
            v_shapefile_record := dmiletic.shapefile_util_pkg.get_polyline_record(p_shapefile, p_offset);
        elsif v_shape_type = 5
        then
            v_shapefile_record := dmiletic.shapefile_util_pkg.get_polygon_record(p_shapefile, p_offset);
        elsif v_shape_type = 8
        then
            v_shapefile_record := dmiletic.shapefile_util_pkg.get_multipoint_record(p_shapefile, p_offset);
        end if;

        return v_shapefile_record;

    end get_shapefile_record;



    function get_shapefile_record(
        p_record_blob in blob
        )
    return dmiletic.shapefile_record
    is
        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_shapefile_record := dmiletic.shapefile_util_pkg.get_shapefile_record(p_record_blob, 1);

        return v_shapefile_record;

    end get_shapefile_record;



    function get_null_record
    return dmiletic.shapefile_record
    is
        v_shapefile_record dmiletic.shapefile_record;
    begin
        v_shapefile_record := dmiletic.shapefile_record(
            0, -- null type
            null,
            null,
            null,
            null,
            null
            );
    end get_null_record;



    function get_point_record(
        p_shapefile in blob,
        p_offset in pls_integer
        )
    return dmiletic.shapefile_record
    is
        v_x number;
        v_y number;

        v_points dmiletic.record_points;
        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_x := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 4), g_big_endian);
        v_y := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 12), g_big_endian);

        v_points := dmiletic.record_points(v_x, v_y);

        v_shapefile_record := dmiletic.shapefile_record(
            1, -- point type
            null,
            null,
            null,
            null,
            v_points
            );

        return v_shapefile_record;

    end get_point_record;



    function get_point_record(
        p_record_blob in blob
        )
    return dmiletic.shapefile_record
    is
        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_shapefile_record := dmiletic.shapefile_util_pkg.get_point_record(p_record_blob, 1);

        return v_shapefile_record;

    end get_point_record;
    
    
    
    function get_multipoint_record(
        p_shapefile in blob,
        p_offset in pls_integer
        )
    return dmiletic.shapefile_record
    is
    
        v_minx number;
        v_miny number;
        v_maxx number;
        v_maxy number;
        
        v_num_points integer;
        
        v_curr_x number;
        v_curr_y number;
    
        v_record_bounding_box dmiletic.bounding_box;
        v_points dmiletic.record_points := dmiletic.record_points();
        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_minx := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 4), g_big_endian);
        v_miny := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 12), g_big_endian);
        v_maxx := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 20), g_big_endian);
        v_maxy := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 28), g_big_endian);
        
        v_record_bounding_box := dmiletic.bounding_box(v_minx, v_miny, v_maxx, v_maxy);
        
        v_num_points := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset + 36), g_big_endian);
        
        for i in 1..v_num_points
        loop
            v_curr_x := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 40 + (i - 1) * 8), g_big_endian);
            v_curr_y := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 48 + (i - 1) * 8), g_big_endian);
            
            v_points.extend(2);
            v_points(v_points.last - 1) := v_curr_x;
            v_points(v_points.last) := v_curr_y;
        end loop;

        v_shapefile_record := dmiletic.shapefile_record(
            8, -- multipoint type
            v_record_bounding_box,
            null,
            v_num_points,
            null,
            v_points
            );

        return v_shapefile_record;

    end get_multipoint_record;
    
    
    
    function get_multipoint_record(
        p_record_blob in blob
        )
    return dmiletic.shapefile_record
    is
        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_shapefile_record := dmiletic.shapefile_util_pkg.get_multipoint_record(p_record_blob, 1);

        return v_shapefile_record;

    end get_multipoint_record;
    
    
    
    function get_polyline_record(
        p_shapefile in blob,
        p_offset in pls_integer
        )
    return dmiletic.shapefile_record
    is
    
        v_offset pls_integer := p_offset;
    
        v_minx number;
        v_miny number;
        v_maxx number;
        v_maxy number;
        
        v_num_parts integer;
        v_num_points integer;
        
        v_curr_part integer;
        v_curr_x number;
        v_curr_y number;
    
        v_record_bounding_box dmiletic.bounding_box;
        v_parts dmiletic.record_parts;
        v_points dmiletic.record_points := dmiletic.record_points();
        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_minx := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 4), g_big_endian);
        v_miny := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 12), g_big_endian);
        v_maxx := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 20), g_big_endian);
        v_maxy := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 28), g_big_endian);
        
        v_record_bounding_box := dmiletic.bounding_box(v_minx, v_miny, v_maxx, v_maxy);
        
        v_num_parts := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset + 36), g_big_endian);
        v_num_points := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset + 40), g_big_endian);
        
        if v_num_parts > 1
        then
            v_parts := dmiletic.record_parts();
            
            for i in 1..v_num_parts
            loop
                v_curr_part := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset + 44 + (i - 1) * 4), g_big_endian);
                
                v_parts.extend();
                v_parts(v_parts.last) := v_curr_part;
            end loop;
            
            v_offset := p_offset + 4 * (v_num_parts - 1);
        end if;
        
        for i in 1..v_num_points
        loop
            v_curr_x := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, v_offset + 48 + (i - 1) * 8), g_big_endian);
            v_curr_y := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, v_offset + 56 + (i - 1) * 8), g_big_endian);
            
            v_points.extend(2);
            v_points(v_points.last - 1) := v_curr_x;
            v_points(v_points.last) := v_curr_y;
        end loop;

        v_shapefile_record := dmiletic.shapefile_record(
            3, -- polyline type
            v_record_bounding_box,
            v_num_parts,
            v_num_points,
            v_parts,
            v_points
            );

        return v_shapefile_record;

    end get_polyline_record;
    
    
    
    function get_polyline_record(
        p_record_blob in blob
        )
    return dmiletic.shapefile_record
    is
        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_shapefile_record := dmiletic.shapefile_util_pkg.get_polyline_record(p_record_blob, 1);

        return v_shapefile_record;

    end get_polyline_record;
    
    
    
    function get_polygon_record(
        p_shapefile in blob,
        p_offset in pls_integer
        )
    return dmiletic.shapefile_record
    is
    
        v_offset pls_integer := p_offset;
    
        v_minx number;
        v_miny number;
        v_maxx number;
        v_maxy number;
        
        v_num_parts integer;
        v_num_points integer;
        
        v_curr_part integer;
        v_curr_x number;
        v_curr_y number;
    
        v_record_bounding_box dmiletic.bounding_box;
        v_parts dmiletic.record_parts;
        v_points dmiletic.record_points := dmiletic.record_points();
        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_minx := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 4), g_big_endian);
        v_miny := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 12), g_big_endian);
        v_maxx := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 20), g_big_endian);
        v_maxy := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, p_offset + 28), g_big_endian);
        
        v_record_bounding_box := dmiletic.bounding_box(v_minx, v_miny, v_maxx, v_maxy);
        
        v_num_parts := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset + 36), g_big_endian);
        v_num_points := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset + 40), g_big_endian);
        
        if v_num_parts > 1
        then
            v_parts := dmiletic.record_parts();
            
            for i in 1..v_num_parts
            loop
                v_curr_part := utl_raw.cast_to_binary_integer(dbms_lob.substr(p_shapefile, 4, p_offset + 44 + (i - 1) * 4), g_big_endian);
                
                v_parts.extend();
                v_parts(v_parts.last) := v_curr_part;
            end loop;
            
            v_offset := p_offset + 4 * (v_num_parts - 1);
        end if;
        
        for i in 1..v_num_points
        loop
            v_curr_x := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, v_offset + 48 + (i - 1) * 8), g_big_endian);
            v_curr_y := utl_raw.cast_to_binary_double(dbms_lob.substr(p_shapefile, 8, v_offset + 56 + (i - 1) * 8), g_big_endian);
            
            v_points.extend(2);
            v_points(v_points.last - 1) := v_curr_x;
            v_points(v_points.last) := v_curr_y;
        end loop;

        v_shapefile_record := dmiletic.shapefile_record(
            5, -- polygon type
            v_record_bounding_box,
            v_num_parts,
            v_num_points,
            v_parts,
            v_points
            );

        return v_shapefile_record;

    end get_polygon_record;
    
    
    
    function get_polygon_record(
        p_record_blob in blob
        )
    return dmiletic.shapefile_record
    is
        v_shapefile_record dmiletic.shapefile_record;
    begin

        v_shapefile_record := dmiletic.shapefile_util_pkg.get_polygon_record(p_record_blob, 1);

        return v_shapefile_record;

    end get_polygon_record;
    
    
    
    
    function shapefile_to_sdo_geometry_set(
        p_shapefile in blob)
    return dmiletic.sdo_geometry_set
    is
        v_shapefile dmiletic.shapefile;
        v_sdo_geometry_set dmiletic.sdo_geometry_set;
    begin
        
        v_shapefile := dmiletic.shapefile_util_pkg.get_shapefile(p_shapefile);
        v_sdo_geometry_set := dmiletic.shapefile_util_pkg.shapefile_to_sdo_geometry_set(v_shapefile);
    
        return v_sdo_geometry_set;
        
    end shapefile_to_sdo_geometry_set;
    
    
    
    function shapefile_to_sdo_geometry_set(
        p_shapefile in dmiletic.shapefile)
    return dmiletic.sdo_geometry_set
    is
    
        v_num_geoms pls_integer;
        v_sdo_geometry_set dmiletic.sdo_geometry_set;
        
        v_curr_record dmiletic.shapefile_record;
        v_curr_geom sdo_geometry;
    
    begin
    
        v_num_geoms := p_shapefile.record_set.count;
        
        v_sdo_geometry_set := dmiletic.sdo_geometry_set();
    
        for g in 1..v_num_geoms
        loop
        
            v_curr_record := p_shapefile.record_set(g);
            v_curr_geom := dmiletic.shapefile_util_pkg.shapefile_record_to_sdo_geometry(v_curr_record);
            
            v_sdo_geometry_set.extend();
            v_sdo_geometry_set(v_sdo_geometry_set.last) := v_curr_geom;
        
        end loop;
        
        return v_sdo_geometry_set;
    
    end shapefile_to_sdo_geometry_set;
    
    
    
    function shapefile_record_to_sdo_geometry(
        p_record in dmiletic.shapefile_record)
    return sdo_geometry
    is
        v_shape_type integer;
        v_sdo_gtype integer;
        v_sdo_point mdsys.sdo_point_type;
        v_sdo_elem_info mdsys.sdo_elem_info_array;
        v_sdo_ordinates mdsys.sdo_ordinate_array;
        v_sdo_geometry mdsys.sdo_geometry;
    begin
    
        v_shape_type := p_record.shape_type;
    
        if v_shape_type = 0
        then
            v_sdo_geometry := null;
        else
            if v_shape_type = 1
            then
                v_sdo_gtype := 2001;
                v_sdo_point := mdsys.sdo_point_type(p_record.points(1), p_record.points(2), 0);
                
            elsif v_shape_type = 3
            then
                if p_record.num_parts > 1
                then
                    v_sdo_gtype := 2006;
                else
                    v_sdo_gtype := 2002;
                    v_sdo_elem_info := mdsys.sdo_elem_info_array(1, 2, 1);
                    
                    for p in 1..p_record.points.count
                    loop
                        v_sdo_ordinates.extend();
                        v_sdo_ordinates(v_sdo_ordinates.last) := p_record.points(p);
                    end loop;
                    
                end if;
            /*    
            elsif v_shape_type = 5
            then
            */
            elsif v_shape_type = 8
            then
                v_sdo_gtype := 2005;
                v_sdo_elem_info := mdsys.sdo_elem_info_array(1, 1, p_record.num_points);
                
                v_sdo_ordinates := mdsys.sdo_ordinate_array();
                
                for p in 1..p_record.points.count
                loop
                    v_sdo_ordinates.extend();
                    v_sdo_ordinates(v_sdo_ordinates.last) := p_record.points(p);
                end loop;
                
            end if;
            
            v_sdo_geometry := mdsys.sdo_geometry(v_sdo_gtype, g_srid, v_sdo_point, v_sdo_elem_info, v_sdo_ordinates);
            
        end if;
        
        return v_sdo_geometry;
        
    end shapefile_record_to_sdo_geometry;
    
    
    
    function sdo_geometry_set_to_shapefile(
        p_geoms in dmiletic.sdo_geometry_set)
    return dmiletic.shapefile
    is
    
        v_curr_record dmiletic.shapefile_record;
        v_curr_record_header dmiletic.shapefile_record_header;
        
        v_record_set dmiletic.shapefile_record_set;
        v_record_header_set dmiletic.shapefile_record_header_set;
        v_shapefile_header dmiletic.shapefile_header;
    
        v_shapefile dmiletic.shapefile;
    begin
    
        v_record_set := dmiletic.shapefile_record_set();
        v_record_header_set := dmiletic.shapefile_record_header_set();
    
        for i in 1..p_geoms.count
        loop
        
            v_curr_record := dmiletic.shapefile_util_pkg.sdo_geometry_to_shapefile_record(p_geoms(i));
            
            v_record_set.extend();
            v_record_set(i) := v_curr_record;
        
        end loop;
        
        v_shapefile := dmiletic.shapefile(v_shapefile_header, v_record_header_set, v_record_set);
        
        return v_shapefile;
    
    end sdo_geometry_set_to_shapefile;
    
    
    
    function sdo_geometry_to_shapefile_record(
        p_geom_sdo in mdsys.sdo_geometry)
    return dmiletic.shapefile_record
    is
        v_bbox dmiletic.bounding_box;
        v_num_parts integer;
        v_num_points integer;
        v_parts dmiletic.record_parts;
        v_points dmiletic.record_points;
        v_record dmiletic.shapefile_record;
    
    begin
    
        if p_geom_sdo is null or p_geom_sdo.sdo_gtype is null
        then
            v_record := dmiletic.shapefile_record(0, null, null, null, null, null);
            
        elsif p_geom_sdo.sdo_gtype = 2001
        then
            if p_geom_sdo.sdo_point is null
            then
                v_points := dmiletic.record_points(p_geom_sdo.sdo_ordinates(1), p_geom_sdo.sdo_ordinates(2));
            else
                v_points := dmiletic.record_points(p_geom_sdo.sdo_point.x, p_geom_sdo.sdo_point.y);
            end if;
            
            v_record := dmiletic.shapefile_record(1, null, null, null, null, null);
            
        elsif p_geom_sdo.sdo_gtype = 2005
        then
            v_bbox := dmiletic.shapefile_util_pkg.sdo_geometry_to_bounding_box(p_geom_sdo);
            v_num_points := p_geom_sdo.sdo_elem_info(3);
            v_points := dmiletic.shapefile_util_pkg.sdo_ordinates_to_record_points(p_geom_sdo.sdo_ordinates);
            
            v_record := dmiletic.shapefile_record(8, v_bbox, null, v_num_points, null, v_points);
            
        elsif p_geom_sdo.sdo_gtype in (2002, 2006)
        then
            v_bbox := dmiletic.shapefile_util_pkg.sdo_geometry_to_bounding_box(p_geom_sdo);
            v_num_parts := trunc(p_geom_sdo.sdo_elem_info.count / 3);
            v_num_points := trunc(p_geom_sdo.sdo_ordinates.count / 2);
            v_parts := dmiletic.shapefile_util_pkg.sdo_elem_info_to_record_parts(p_geom_sdo.sdo_elem_info);
            v_points := dmiletic.shapefile_util_pkg.sdo_ordinates_to_record_points(p_geom_sdo.sdo_ordinates);
            
            v_record := dmiletic.shapefile_record(8, v_bbox, v_num_parts, v_num_points, v_parts, v_points);
            
        elsif p_geom_sdo.sdo_gtype in (2003, 2007)
        then
            v_bbox := dmiletic.shapefile_util_pkg.sdo_geometry_to_bounding_box(p_geom_sdo);
            v_num_parts := trunc(p_geom_sdo.sdo_elem_info.count / 3);
            v_num_points := trunc(p_geom_sdo.sdo_ordinates.count / 2);
            v_parts := dmiletic.shapefile_util_pkg.sdo_elem_info_to_record_parts(p_geom_sdo.sdo_elem_info);
            v_points := dmiletic.shapefile_util_pkg.sdo_ordinates_to_record_points(p_geom_sdo.sdo_ordinates);
            
            v_record := dmiletic.shapefile_record(8, v_bbox, v_num_parts, v_num_points, v_parts, v_points);
        end if;
    
        return v_record;
    
    end sdo_geometry_to_shapefile_record;
    
    
    
    function sdo_geometry_to_bounding_box(
        p_geom_sdo in mdsys.sdo_geometry)
    return dmiletic.bounding_box
    is
        v_minx number;
        v_miny number;
        v_maxx number;
        v_maxy number;
        
        v_bounding_box dmiletic.bounding_box;
    begin
    
        if p_geom_sdo.sdo_gtype = 2001
        then
            if p_geom_sdo.sdo_point is not null
            then
                v_minx := p_geom_sdo.sdo_point.x;
                v_maxx := p_geom_sdo.sdo_point.x;
                v_miny := p_geom_sdo.sdo_point.y;
                v_maxy := p_geom_sdo.sdo_point.y;
            else
                v_minx := p_geom_sdo.sdo_ordinates(1);
                v_maxx := p_geom_sdo.sdo_ordinates(1);
                v_miny := p_geom_sdo.sdo_ordinates(2);
                v_maxy := p_geom_sdo.sdo_ordinates(2);
            end if;
        else
            for i in 1..p_geom_sdo.sdo_ordinates.count
            loop
            
                if mod(i, 2) = 1
                then
                    v_minx := least(v_minx, p_geom_sdo.sdo_ordinates(i));
                    v_maxx := greatest(v_minx, p_geom_sdo.sdo_ordinates(i));
                else
                    v_miny := least(v_minx, p_geom_sdo.sdo_ordinates(i));
                    v_maxy := greatest(v_minx, p_geom_sdo.sdo_ordinates(i));            
                end if;
        
            end loop;
        end if;
        
        v_bounding_box := dmiletic.bounding_box(v_minx, v_miny, v_maxx, v_maxy);
        
        return v_bounding_box;
        
    end sdo_geometry_to_bounding_box;
    
    
    
    function sdo_elem_info_to_record_parts(
        p_sdo_elem_info in mdsys.sdo_elem_info_array)
    return dmiletic.record_parts
    is
        v_num_parts integer;
        v_parts dmiletic.record_parts;
    begin
    
        v_num_parts := trunc(p_sdo_elem_info.count / 3);
    
        if v_num_parts > 1
        then
            for i in 1..v_num_parts
            loop
                v_parts.extend();
                v_parts(i) := p_sdo_elem_info(1 + (i - 1) * 3) - 1;
            end loop;
        end if;
        
        return v_parts;
    
    end sdo_elem_info_to_record_parts;
    
    
    
    function sdo_ordinates_to_record_points(
        p_sdo_ordinates in mdsys.sdo_ordinate_array)
    return dmiletic.record_points
    is
    
        v_record_points dmiletic.record_points;
    begin
        
        v_record_points := dmiletic.record_points();
        
        for i in 1..p_sdo_ordinates.count
        loop
            v_record_points.extend();
            v_record_points(i) := p_sdo_ordinates(i);
        end loop;
        
        return v_record_points;
        
    end sdo_ordinates_to_record_points;



    -- log any message into sdo2shp_log
    procedure log(
        p_msg in varchar2)
    is
        pragma autonomous_transaction;
    begin

        insert into dmiletic.sdo2shp_log (
            log_id,
            log_date,
            msg
        ) values (
            dmiletic.sdo2shp_seq.nextval,
            sysdate,
            p_msg
        );

        commit;

    end log;

end shapefile_util_pkg;