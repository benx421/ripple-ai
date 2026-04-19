INSERT INTO nodes (name, type, health) VALUES
    ('Yangtze Electronics',      'SUPPLIER',             1.0),
    ('Shenzhen Components',      'SUPPLIER',             1.0),
    ('Rhine Valley Metals',      'SUPPLIER',             1.0),
    ('Mumbai Textiles',          'SUPPLIER',             1.0),
    ('Seoul Semiconductor',      'SUPPLIER',             1.0),
    ('Shanghai Port',            'PORT',                 1.0),
    ('Rotterdam Port',           'PORT',                 1.0),
    ('Los Angeles Port',         'PORT',                 1.0),
    ('Singapore Assembly Plant', 'FACTORY',              1.0),
    ('Berlin Assembly Plant',    'FACTORY',              1.0),
    ('Detroit Manufacturing',    'FACTORY',              1.0),
    ('London DC',                'DISTRIBUTION_CENTRE',  1.0),
    ('Chicago DC',               'DISTRIBUTION_CENTRE',  1.0),
    ('EuroMart',                 'RETAILER',             1.0),
    ('AmeriShop',                'RETAILER',             1.0),
    ('AsiaPacific Retail',       'RETAILER',             1.0);

INSERT INTO edges (origin_id, dest_id, lead_time_days) VALUES
    -- Suppliers to Ports
    ((SELECT id FROM nodes WHERE name = 'Yangtze Electronics'),      (SELECT id FROM nodes WHERE name = 'Shanghai Port'),             3),
    ((SELECT id FROM nodes WHERE name = 'Shenzhen Components'),      (SELECT id FROM nodes WHERE name = 'Shanghai Port'),             2),
    ((SELECT id FROM nodes WHERE name = 'Seoul Semiconductor'),      (SELECT id FROM nodes WHERE name = 'Shanghai Port'),             4),
    ((SELECT id FROM nodes WHERE name = 'Rhine Valley Metals'),      (SELECT id FROM nodes WHERE name = 'Rotterdam Port'),            4),
    ((SELECT id FROM nodes WHERE name = 'Mumbai Textiles'),          (SELECT id FROM nodes WHERE name = 'Rotterdam Port'),           12),
    -- Ports to Factories
    ((SELECT id FROM nodes WHERE name = 'Shanghai Port'),            (SELECT id FROM nodes WHERE name = 'Singapore Assembly Plant'),  5),
    ((SELECT id FROM nodes WHERE name = 'Shanghai Port'),            (SELECT id FROM nodes WHERE name = 'Berlin Assembly Plant'),    25),
    ((SELECT id FROM nodes WHERE name = 'Shanghai Port'),            (SELECT id FROM nodes WHERE name = 'Detroit Manufacturing'),    18),
    ((SELECT id FROM nodes WHERE name = 'Rotterdam Port'),           (SELECT id FROM nodes WHERE name = 'Berlin Assembly Plant'),     3),
    ((SELECT id FROM nodes WHERE name = 'Rotterdam Port'),           (SELECT id FROM nodes WHERE name = 'Detroit Manufacturing'),    12),
    ((SELECT id FROM nodes WHERE name = 'Los Angeles Port'),         (SELECT id FROM nodes WHERE name = 'Detroit Manufacturing'),     5),
    -- Factories to Distribution Centres
    ((SELECT id FROM nodes WHERE name = 'Singapore Assembly Plant'), (SELECT id FROM nodes WHERE name = 'London DC'),                15),
    ((SELECT id FROM nodes WHERE name = 'Berlin Assembly Plant'),    (SELECT id FROM nodes WHERE name = 'London DC'),                 3),
    ((SELECT id FROM nodes WHERE name = 'Berlin Assembly Plant'),    (SELECT id FROM nodes WHERE name = 'Chicago DC'),               10),
    ((SELECT id FROM nodes WHERE name = 'Detroit Manufacturing'),    (SELECT id FROM nodes WHERE name = 'Chicago DC'),                2),
    -- Distribution Centres to Retailers
    ((SELECT id FROM nodes WHERE name = 'London DC'),                (SELECT id FROM nodes WHERE name = 'EuroMart'),                  2),
    ((SELECT id FROM nodes WHERE name = 'London DC'),                (SELECT id FROM nodes WHERE name = 'AsiaPacific Retail'),       14),
    ((SELECT id FROM nodes WHERE name = 'Chicago DC'),               (SELECT id FROM nodes WHERE name = 'AmeriShop'),                 2),
    ((SELECT id FROM nodes WHERE name = 'Chicago DC'),               (SELECT id FROM nodes WHERE name = 'EuroMart'),                  8);
