CREATE TYPE nodetype AS ENUM ('SUPPLIER', 'PORT', 'FACTORY', 'DISTRIBUTION_CENTRE', 'RETAILER');
CREATE TYPE disruptiontype AS ENUM ('STRIKE', 'WEATHER', 'GEOPOLITICAL', 'INFRASTRUCTURE');
CREATE TYPE logstatus AS ENUM ('ON_TIME', 'DELAYED', 'CANCELLED', 'BLOCKED');

CREATE TABLE nodes (
    id     SERIAL PRIMARY KEY,
    name   TEXT NOT NULL UNIQUE,
    type   nodetype NOT NULL,
    health DOUBLE PRECISION NOT NULL
);

CREATE TABLE edges (
    id             SERIAL PRIMARY KEY,
    origin_id      INTEGER NOT NULL REFERENCES nodes(id),
    dest_id        INTEGER NOT NULL REFERENCES nodes(id),
    lead_time_days INTEGER NOT NULL
);
CREATE INDEX ix_edges_origin_id ON edges(origin_id);
CREATE INDEX ix_edges_dest_id   ON edges(dest_id);

CREATE TABLE disruptions (
    id            SERIAL PRIMARY KEY,
    node_id       INTEGER NOT NULL REFERENCES nodes(id),
    type          disruptiontype NOT NULL,
    severity      DOUBLE PRECISION NOT NULL,
    triggered_at  INTEGER NOT NULL,
    duration_days INTEGER NOT NULL
);
CREATE INDEX ix_disruptions_node_id ON disruptions(node_id);

CREATE TABLE logistics_logs (
    id           SERIAL PRIMARY KEY,
    origin_id    INTEGER NOT NULL REFERENCES nodes(id),
    dest_id      INTEGER NOT NULL REFERENCES nodes(id),
    status       logstatus NOT NULL,
    impact_score DOUBLE PRECISION NOT NULL,
    expected_day INTEGER NOT NULL,
    revised_day  INTEGER,
    description  TEXT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX ix_logistics_logs_origin_id ON logistics_logs(origin_id);
CREATE INDEX ix_logistics_logs_dest_id   ON logistics_logs(dest_id);
