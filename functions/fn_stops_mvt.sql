create or replace function fn_stops_mvt(x integer, y integer, z integer) returns bytea as 
$$
declare 
    bbox geometry := fn_bbox(x, y, z);
    bbox_4326 geometry := st_transform(bbox, 4326);
    tile bytea;
begin
select st_asmvt(s, 'stop', 4096, 'mvt_geom') into tile
from (
    select
        st.id,
        st.name,
        la.colour as organisation_colour,
        to_char(min(sc.visit + rs.arrival), 'DDth FMMonth FMHH:MIpm') as next_visiting,
        st_asmvtgeom(st_transform(st.geom, 3857), bbox, 4096, 256, true) as mvt_geom
    from stop st
    join route_stop rs on rs.stop_id = st.id
    join route r on r.id = rs.route_id
    join mobile m on m.id = r.mobile_id
    join local_authority la on la.id = m.local_authority_id
    join route_schedule sc on sc.route_id = r.id and not sc.visit::text = any (coalesce(rs.exceptions, array[]::text[]))
    where st_intersects(st.geom, bbox_4326)
    group by st.id, st.name, la.colour, st.geom
    having min(sc.visit + rs.arrival) is not null
) as s;
return tile;
end;
$$
language plpgsql stable parallel safe;
