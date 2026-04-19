# Ripple AI

In this project, you will simulate how disruptions cascade through a supply chain graph.

## Read This First

A supply chain is a web of suppliers, factories, ports, and retailers wired together by shipping routes. When one of them goes down, the damage doesn't stay local. Lead times blow out three hops away. Retailers see empty shelves weeks after the news has moved on. You will build the engine that models that propagation.

Don't try to be realistic about global trade. The learning is in the engineering where you reason about graphs, draw the line between graph math and LLM judgment, and handle async I/O against a DB and an LLM at the same time.

## Prerequisites

- Docker and Docker Compose
- A language you're comfortable with. Python is recommended. The ecosystem around Postgres, async, graph libraries, and OpenAI-compatible clients is easy here.
- An OpenAI-compatible LLM endpoint. Ollama running locally works, as does the HuggingFace Inference API or OpenAI directly.

## The Scenario

You've been given a seeded supply chain: suppliers, ports, factories, distribution centres, and retailers, connected as a Directed Acyclic Graph (DAG) by shipping routes. Each route has a lead time in days. Each node has a health value from 0.0 to 1.0 representing operational capacity.

When a disruption occurs at a node, for instance a strike or a storm, it affects that node's health. The damage then propagates downstream along the graph, attenuated by distance.

## Simplifying Assumptions

- The graph is a DAG. No cycles and edges always go upstream to downstream.
- The simulation runs on a discrete tick. One tick is one day, and there is no real-time clock.
- Each disruption causes one LLM call covering every affected node.
- Only the nodes and edges you're given.
- One disruption at a time is fine. Overlapping disruptions aren't required.
- No UI. Deliver an HTTP API.

## What You'll Learn

- Modelling a real system as a DAG and reasoning about reachability and path distance
- Separating deterministic graph math from LLM judgment calls
- Async I/O across multiple external dependencies (DB and LLM)
- Keeping an LLM from hallucinating by constraining its output with tool calling or JSON mode
- Simulation time versus wall time

## Core Task

Build a cascade engine exposed as an HTTP API.

The API surface, at minimum:

- `POST /disruptions` with body `{node_id, type, severity, duration_days}`. Returns a cascade output conforming to [`cascade.schema.json`](./schemas/cascade.schema.json).
- `POST /tick`. Advances the simulation by one day. Returns a clock response conforming to [`clock.schema.json`](./schemas/clock.schema.json).
- `POST /advance` with body `{days: N}`. Advances N days. Returns a clock response conforming to [`clock.schema.json`](./schemas/clock.schema.json).
- `GET /graph`. Returns the current graph conforming to [`graph.schema.json`](./schemas/graph.schema.json).
- `GET /logs`. Returns log entries conforming to [`logs.schema.json`](./schemas/logs.schema.json). Supports `?node_id=<int>` and `?since_day=<int>` filters.

Under the hood, each disruption must:

1. Apply the effect to the origin node
2. Find all downstream affected nodes and their path distances from the origin
3. Ask an LLM for per-node impact and a short narrative in one call
4. Write logistics log entries for affected nodes
5. Update node health per the decay model
6. Recover health once a disruption's `duration_days` has elapsed

## System Architecture

```mermaid
flowchart TB
    Client(["HTTP Client"])

    subgraph Engine["Cascade Engine"]
        direction LR
        Trigger --> Traverse --> Reason --> Propagate
    end

    Graph["Supply Chain Graph"]
    LLM["LLM"]
    PG[("Postgres")]

    Client -->|disruption| Trigger
    Propagate -->|cascade output| Client

    Trigger --> PG
    Traverse <-->|affected nodes| Graph
    Reason <-->|impact| LLM
    Propagate --> PG
```

## Running the Database

- [`db/schema.sql`](./db/schema.sql) and [`db/seed.sql`](./db/seed.sql): Postgres schema and seed graph.
- [`docker-compose.yaml`](./docker-compose.yaml): brings up Postgres on port 5432.
- [`schemas/`](./schemas): JSON schemas for every API response. Your implementation must conform to each one.

Start the database:

```bash
docker compose up -d
```

On first boot, Postgres runs every `.sql` file in `docker-entrypoint-initdb.d` in order, so `schema.sql` is applied and then `seed.sql` populates the graph. Subsequent boots do nothing because the volume persists. If you change `schema.sql` or `seed.sql`, reset with `docker compose down -v`.

Connect to the database at:

```text
postgresql://ripple:ripple@localhost:5432/ripple
```

Verify the data loaded:

```bash
docker compose exec db psql -U ripple -c 'SELECT count(*) FROM nodes, edges;'
```

## Requirements

1. **Deterministic traversal.** Given the same disruption on the same graph, the set of affected nodes and their path distances must be identical every run.
2. **One LLM call per disruption.** Pass the full affected list in one request.
3. **Structured LLM output.** Use tool calling, JSON mode, or the equivalent for your model. Do not parse free-form text. On malformed output, retry once and fail loudly.
4. **Async I/O.** All DB and LLM calls must be non-blocking.
5. **Attenuation.** Severity must decay with path distance. Cascades should die out on their own without a hard-coded max-hop rule. Justify your formula in `TRADEOFFS.md`.
6. **Recovery.** After `duration_days` elapses, affected nodes must recover health over time until they reach their pre-disruption values.
7. **Idempotent ticks.** Calling `tick` twice on day N must not change state the second time.
8. **Cascade termination.** Propagation stops for any node whose propagated severity falls below a threshold you define. State it in `TRADEOFFS.md`.
9. **Schema conformance.** Every API response must validate against its corresponding schema in [`schemas/`](./schemas).

## Deliverables

Submit in your own repository:

1. **Working cascade engine** delivered as an HTTP API, containerised so it runs with `docker compose up`.
2. **Test suite** covering cascade propagation, termination, health decay, recovery, and schema conformance of the output.
3. **`TRADEOFFS.md`** answering:
   - What decay formula did you use and why?
   - What termination threshold did you set and why?
   - How did you handle LLM failures (timeout, malformed output, rate limits)?

## Resources

Problem domain:

- [Bullwhip effect](https://en.wikipedia.org/wiki/Bullwhip_effect)

Graph algorithms:

- [NetworkX tutorial](https://networkx.org/documentation/stable/tutorial.html)
- [Shortest paths in a DAG](https://en.wikipedia.org/wiki/Shortest_path_problem)

Structured LLM output:

- [OpenAI function calling](https://platform.openai.com/docs/guides/function-calling)
- [Ollama OpenAI compatibility](https://ollama.com/blog/openai-compatibility)

Async:

- [Python asyncio](https://docs.python.org/3/library/asyncio.html)
- [SQLAlchemy async](https://docs.sqlalchemy.org/en/20/orm/extensions/asyncio.html)

## Submission

Build the project in your own repository. To submit:

1. Develop on a branch.
2. Open a pull request against your own main.
3. Tag me (@benx421) on the PR when it's ready for review.
