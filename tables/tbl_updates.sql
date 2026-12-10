create table updates (
	type character varying (200) not null,
	updated timestamp with time zone,
	constraint pk_updates_type primary key (type)
);

cluster updates using pk_updates_type;