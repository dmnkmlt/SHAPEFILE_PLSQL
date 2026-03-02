create or replace type bounding_box as object(
    minx number,
    miny number,
    maxx number,
    maxy number
);

create or replace type list as varray(300) of varchar2(4000);

create or replace type list_int as varray(300) of number;

create or replace type record_bounding_box as object(
    minx number,
    miny number,
    maxx number,
    maxy number
);

create or replace type record_parts as table of integer;

create or replace type record_points as table of number;

create or replace type sdo_geometry_set as table of mdsys.sdo_geometry;

create or replace type shapefile as object(
    shapefile_header dmiletic.shapefile_header,
    record_header_set dmiletic.shapefile_record_header_set,
    record_set dmiletic.shapefile_record_set
);

create or replace type shapefile_bounding_box as object(
    minx number,
    miny number,
    maxx number,
    maxy number
);

create or replace type shapefile_header as object(
    file_code integer,
    v1 integer,
    v2 integer,
    v3 integer,
    v4 integer,
    v5 integer,
    file_length integer,
    version integer,
    shape_type integer,
    minx number,
    miny number,
    maxx number,
    maxy number,
    minz number,
    maxz number,
    minm number,
    maxm number
);

create or replace type shapefile_record as object(
    shape_type integer,
    box dmiletic.bounding_box,
    num_parts integer,
    num_points integer,
    parts dmiletic.record_parts,
    points dmiletic.record_points
);

create or replace type shapefile_record_header as object(
    record_number integer,
    record_length integer
);

create or replace type shapefile_record_header_set as table of dmiletic.shapefile_record_header;

create or replace type shapefile_record_set as table of dmiletic.shapefile_record;