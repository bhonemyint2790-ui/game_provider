cyberlinn@cyberlinn-comp:~/Desktop/slotProject/game-provider$  docker compose up -d --build
[+] Building 91.1s (17/17) FINISHED                                             
 => [internal] load local bake definitions                                 0.0s
 => => reading from stdin 621B                                             0.0s
 => [internal] load build definition from Dockerfile                       0.0s
 => => transferring dockerfile: 1.65kB                                     0.0s
 => [internal] load metadata for docker.io/library/node:20-alpine         10.8s
 => [internal] load .dockerignore                                          0.0s
 => => transferring context: 344B                                          0.0s
 => [base 1/9] FROM docker.io/library/node:20-alpine@sha256:fb4cd12c85ee0  0.0s
 => => resolve docker.io/library/node:20-alpine@sha256:fb4cd12c85ee03686f  0.0s
 => [internal] load build context                                          0.2s
 => => transferring context: 151.12kB                                      0.2s
 => CACHED [base 2/9] WORKDIR /app                                         0.0s
 => CACHED [base 3/9] RUN apk add --no-cache dumb-init                     0.0s
 => CACHED [base 4/9] COPY package*.json ./                                0.0s
 => CACHED [base 5/9] RUN npm ci --include=dev                             0.0s
 => CACHED [base 6/9] COPY . .                                             0.0s
 => CACHED [base 7/9] RUN npm run build                                    0.0s
 => CACHED [base 8/9] RUN ls -laR dist/ | head -50                         0.0s
 => CACHED [base 9/9] RUN addgroup -g 1001 -S nodejs &&     adduser -S ne  0.0s
 => CACHED [production 1/1] RUN npm prune --omit=dev                       0.0s
 => exporting to image                                                    79.3s
 => => exporting layers                                                   63.0s
 => => exporting manifest sha256:97a5786a8221a6069610fb23d052896457ceae7e  0.0s
 => => exporting config sha256:044651a41a2f274ddb3ba064672426def5985ca9e7  0.0s
 => => exporting attestation manifest sha256:8887ce24a34ddd217e94bcde953a  0.0s
 => => exporting manifest list sha256:7bc286d0aba64a2bfc234f8dfa1d1588309  0.0s
 => => naming to docker.io/library/game-provider-game-provider:latest      0.0s
 => => unpacking to docker.io/library/game-provider-game-provider:latest  16.2s
 => resolving provenance for metadata file                                 0.0s
[+] Running 4/4
 ✔ game-provider-game-provider    Built                                    0.0s 
 ✔ Container game-provider-redis  Healt...                                11.3s 
 ✔ Container game-provider-db     Healthy                                 11.3s 
 ✔ Container game-provider-api    Started                                 11.2s 
cyberlinn@cyberlinn-comp:~/Desktop/slotProject/game-provider$  docker compose ps && echo '---' && curl -sS http://localhost:3000/health || true
NAME                     IMAGE                                   COMMAND                  SERVICE           CREATED              STATUS                          PORTS
game-provider-api        game-provider-game-provider             "dumb-init -- node d…"   game-provider     About a minute ago   Restarting (1) 30 seconds ago   
game-provider-db         postgres:16-alpine                      "docker-entrypoint.s…"   postgres          About a minute ago   Up About a minute (healthy)     0.0.0.0:5432->5432/tcp
game-provider-pgadmin    dpage/pgadmin4:latest                   "/entrypoint.sh"         pgadmin           4 weeks ago          Restarting (1) 58 seconds ago   
game-provider-redis      redis:7-alpine                          "docker-entrypoint.s…"   redis             About a minute ago   Up About a minute (healthy)     0.0.0.0:6379->6379/tcp
game-provider-redis-ui   rediscommander/redis-commander:latest   "/usr/bin/dumb-init …"   redis-commander   4 weeks ago          Up 18 minutes (healthy)         0.0.0.0:8081->8081/tcp
---
curl: (7) Failed to connect to localhost port 3000 after 4 ms: Couldn't connect to server
cyberlinn@cyberlinn-comp:~/Desktop/slotProject/game-provider$  docker compose logs --tail=200 game-provider
game-provider-api  |       at async GameSettingsService.onModuleInit (/app/dist/src/admin/game-settings.service.js:28:9)
game-provider-api  |       at async Promise.all (index 0) {
game-provider-api  |     length: 114,
game-provider-api  |     severity: 'ERROR',
game-provider-api  |     code: '42P01',
game-provider-api  |     detail: undefined,
game-provider-api  |     hint: undefined,
game-provider-api  |     position: '2060',
game-provider-api  |     internalPosition: undefined,
game-provider-api  |     internalQuery: undefined,
game-provider-api  |     where: undefined,
game-provider-api  |     schema: undefined,
game-provider-api  |     table: undefined,
game-provider-api  |     column: undefined,
game-provider-api  |     dataType: undefined,
game-provider-api  |     constraint: undefined,
game-provider-api  |     file: 'parse_relation.c',
game-provider-api  |     line: '1449',
game-provider-api  |     routine: 'parserOpenTable'
game-provider-api  |   },
game-provider-api  |   length: 114,
game-provider-api  |   severity: 'ERROR',
game-provider-api  |   code: '42P01',
game-provider-api  |   detail: undefined,
game-provider-api  |   hint: undefined,
game-provider-api  |   position: '2060',
game-provider-api  |   internalPosition: undefined,
game-provider-api  |   internalQuery: undefined,
game-provider-api  |   where: undefined,
game-provider-api  |   schema: undefined,
game-provider-api  |   table: undefined,
game-provider-api  |   column: undefined,
game-provider-api  |   dataType: undefined,
game-provider-api  |   constraint: undefined,
game-provider-api  |   file: 'parse_relation.c',
game-provider-api  |   line: '1449',
game-provider-api  |   routine: 'parserOpenTable'
game-provider-api  | }
game-provider-api  | 
game-provider-api  | Node.js v20.20.2
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [NestFactory] Starting Nest application...
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] AppModule dependencies initialized +38ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] DatabaseModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] TypeOrmModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] ConfigHostModule dependencies initialized +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] ServeStaticModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] ServeStaticModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] ConfigModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] ConfigModule dependencies initialized +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] RedisModule dependencies initialized +66ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] HealthModule dependencies initialized +1ms
game-provider-api  | query: SELECT version()
game-provider-api  | query: SELECT * FROM current_schema()
game-provider-api  | query: CREATE EXTENSION IF NOT EXISTS "uuid-ossp"
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] TypeOrmCoreModule dependencies initialized +83ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] TypeOrmModule dependencies initialized +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] TypeOrmModule dependencies initialized +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] TypeOrmModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] TypeOrmModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] TypeOrmModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] TypeOrmModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] WebhookModule dependencies initialized +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] GamesModule dependencies initialized +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] AgentModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] AdminModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [InstanceLoader] PoolModule dependencies initialized +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RoutesResolver] HealthController {/health}: +124ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/health, GET} route +6ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RoutesResolver] AgentController {/api/v1/agent}: +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/auth, POST} route +2ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/login, POST} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/profile, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/profile, PUT} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/password, PUT} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/transactions, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/games, GET} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/games/settings, GET} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/games/:gameCode/settings, PUT} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/games/:gameCode/settings/reset, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/sessions, POST} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/:id, GET} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/:id, PUT} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/:id/password, PUT} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/:id/credits, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/:id/credit, POST} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/:id/debit, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/:id/transactions, GET} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/:id/regenerate-key, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/:id, DELETE} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/agents/reset-all-credits, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/operators, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/agent/operators, POST} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RoutesResolver] AdminController {/api/v1/admin}: +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/stats, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/sessions, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/sessions/:id, GET} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/transactions, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/rounds, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/operators, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/operators/:id, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/operators/:id, PUT} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/operators/:id/regenerate-key, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/games, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/games/:gameCode, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/games/:gameCode, PUT} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/admin/games/sync, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RoutesResolver] GamesController {/api/vgames}: +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames/test/generate-token/:userId/:game, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames/test/generate-token/:userId/:game/:agentId, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames/test/agents, GET} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames/:token/session, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames/:token/spin, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames/:token/icons, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames/:token/info, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames/:token/config, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/vgames/:token/logs, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RoutesResolver] PoolController {/api/v1/pool}: +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/pool/:agentId, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/pool/:agentId/limits, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/pool/:agentId/deposit, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/pool/:agentId/withdraw, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/pool/:agentId/phase, PUT} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/pool/:agentId/config, PUT} route +1ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/pool/:agentId/transactions, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/pool/:agentId/stats, GET} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RouterExplorer] Mapped {/api/v1/pool/:agentId/reset-stats, POST} route +0ms
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [RedisService] Redis connected successfully
game-provider-api  | [Nest] 7  - 06/23/2026, 9:12:54 AM     LOG [GameSettingsService] Sincronizando configurações de jogos...
game-provider-api  | query: SELECT "GameSettings"."id" AS "GameSettings_id", "GameSettings"."game_code" AS "GameSettings_game_code", "GameSettings"."game_name" AS "GameSettings_game_name", "GameSettings"."is_active" AS "GameSettings_is_active", "GameSettings"."rtp" AS "GameSettings_rtp", "GameSettings"."volatility" AS "GameSettings_volatility", "GameSettings"."min_bet" AS "GameSettings_min_bet", "GameSettings"."max_bet" AS "GameSettings_max_bet", "GameSettings"."default_bet" AS "GameSettings_default_bet", "GameSettings"."bet_sizes" AS "GameSettings_bet_sizes", "GameSettings"."base_bets" AS "GameSettings_base_bets", "GameSettings"."max_level" AS "GameSettings_max_level", "GameSettings"."num_lines" AS "GameSettings_num_lines", "GameSettings"."win_chance" AS "GameSettings_win_chance", "GameSettings"."lose_chance" AS "GameSettings_lose_chance", "GameSettings"."has_free_spin" AS "GameSettings_has_free_spin", "GameSettings"."has_bonus_game" AS "GameSettings_has_bonus_game", "GameSettings"."has_jackpot" AS "GameSettings_has_jackpot", "GameSettings"."jackpot_mini" AS "GameSettings_jackpot_mini", "GameSettings"."jackpot_minor" AS "GameSettings_jackpot_minor", "GameSettings"."jackpot_major" AS "GameSettings_jackpot_major", "GameSettings"."jackpot_grand" AS "GameSettings_jackpot_grand", "GameSettings"."max_win_per_spin" AS "GameSettings_max_win_per_spin", "GameSettings"."max_multiplier" AS "GameSettings_max_multiplier", "GameSettings"."promo_multiplier" AS "GameSettings_promo_multiplier", "GameSettings"."promo_mode" AS "GameSettings_promo_mode", "GameSettings"."promo_name" AS "GameSettings_promo_name", "GameSettings"."promo_start" AS "GameSettings_promo_start", "GameSettings"."promo_end" AS "GameSettings_promo_end", "GameSettings"."thumbnail_url" AS "GameSettings_thumbnail_url", "GameSettings"."description" AS "GameSettings_description", "GameSettings"."category" AS "GameSettings_category", "GameSettings"."provider" AS "GameSettings_provider", "GameSettings"."created_at" AS "GameSettings_created_at", "GameSettings"."updated_at" AS "GameSettings_updated_at" FROM "game_settings" "GameSettings" WHERE (("GameSettings"."game_code" = $1)) LIMIT 1 -- PARAMETERS: ["fortunetiger"]
game-provider-api  | query failed: SELECT "GameSettings"."id" AS "GameSettings_id", "GameSettings"."game_code" AS "GameSettings_game_code", "GameSettings"."game_name" AS "GameSettings_game_name", "GameSettings"."is_active" AS "GameSettings_is_active", "GameSettings"."rtp" AS "GameSettings_rtp", "GameSettings"."volatility" AS "GameSettings_volatility", "GameSettings"."min_bet" AS "GameSettings_min_bet", "GameSettings"."max_bet" AS "GameSettings_max_bet", "GameSettings"."default_bet" AS "GameSettings_default_bet", "GameSettings"."bet_sizes" AS "GameSettings_bet_sizes", "GameSettings"."base_bets" AS "GameSettings_base_bets", "GameSettings"."max_level" AS "GameSettings_max_level", "GameSettings"."num_lines" AS "GameSettings_num_lines", "GameSettings"."win_chance" AS "GameSettings_win_chance", "GameSettings"."lose_chance" AS "GameSettings_lose_chance", "GameSettings"."has_free_spin" AS "GameSettings_has_free_spin", "GameSettings"."has_bonus_game" AS "GameSettings_has_bonus_game", "GameSettings"."has_jackpot" AS "GameSettings_has_jackpot", "GameSettings"."jackpot_mini" AS "GameSettings_jackpot_mini", "GameSettings"."jackpot_minor" AS "GameSettings_jackpot_minor", "GameSettings"."jackpot_major" AS "GameSettings_jackpot_major", "GameSettings"."jackpot_grand" AS "GameSettings_jackpot_grand", "GameSettings"."max_win_per_spin" AS "GameSettings_max_win_per_spin", "GameSettings"."max_multiplier" AS "GameSettings_max_multiplier", "GameSettings"."promo_multiplier" AS "GameSettings_promo_multiplier", "GameSettings"."promo_mode" AS "GameSettings_promo_mode", "GameSettings"."promo_name" AS "GameSettings_promo_name", "GameSettings"."promo_start" AS "GameSettings_promo_start", "GameSettings"."promo_end" AS "GameSettings_promo_end", "GameSettings"."thumbnail_url" AS "GameSettings_thumbnail_url", "GameSettings"."description" AS "GameSettings_description", "GameSettings"."category" AS "GameSettings_category", "GameSettings"."provider" AS "GameSettings_provider", "GameSettings"."created_at" AS "GameSettings_created_at", "GameSettings"."updated_at" AS "GameSettings_updated_at" FROM "game_settings" "GameSettings" WHERE (("GameSettings"."game_code" = $1)) LIMIT 1 -- PARAMETERS: ["fortunetiger"]
game-provider-api  | error: error: relation "game_settings" does not exist
game-provider-api  | /app/node_modules/typeorm/driver/postgres/PostgresQueryRunner.js:216
game-provider-api  |             throw new QueryFailedError_1.QueryFailedError(query, parameters, err);
game-provider-api  |                   ^
game-provider-api  | 
game-provider-api  | QueryFailedError: relation "game_settings" does not exist
game-provider-api  |     at PostgresQueryRunner.query (/app/node_modules/typeorm/driver/postgres/PostgresQueryRunner.js:216:19)
game-provider-api  |     at process.processTicksAndRejections (node:internal/process/task_queues:95:5)
game-provider-api  |     at async SelectQueryBuilder.loadRawResults (/app/node_modules/typeorm/query-builder/SelectQueryBuilder.js:2231:25)
game-provider-api  |     at async SelectQueryBuilder.executeEntitiesAndRawResults (/app/node_modules/typeorm/query-builder/SelectQueryBuilder.js:2079:26)
game-provider-api  |     at async SelectQueryBuilder.getRawAndEntities (/app/node_modules/typeorm/query-builder/SelectQueryBuilder.js:684:29)
game-provider-api  |     at async SelectQueryBuilder.getOne (/app/node_modules/typeorm/query-builder/SelectQueryBuilder.js:711:25)
game-provider-api  |     at async GameSettingsService.syncGamesFromConfig (/app/dist/src/admin/game-settings.service.js:34:30)
game-provider-api  |     at async GameSettingsService.onModuleInit (/app/dist/src/admin/game-settings.service.js:28:9)
game-provider-api  |     at async Promise.all (index 0)
game-provider-api  |     at async callModuleInitHook (/app/node_modules/@nestjs/core/hooks/on-module-init.hook.js:43:5) {
game-provider-api  |   query: 'SELECT "GameSettings"."id" AS "GameSettings_id", "GameSettings"."game_code" AS "GameSettings_game_code", "GameSettings"."game_name" AS "GameSettings_game_name", "GameSettings"."is_active" AS "GameSettings_is_active", "GameSettings"."rtp" AS "GameSettings_rtp", "GameSettings"."volatility" AS "GameSettings_volatility", "GameSettings"."min_bet" AS "GameSettings_min_bet", "GameSettings"."max_bet" AS "GameSettings_max_bet", "GameSettings"."default_bet" AS "GameSettings_default_bet", "GameSettings"."bet_sizes" AS "GameSettings_bet_sizes", "GameSettings"."base_bets" AS "GameSettings_base_bets", "GameSettings"."max_level" AS "GameSettings_max_level", "GameSettings"."num_lines" AS "GameSettings_num_lines", "GameSettings"."win_chance" AS "GameSettings_win_chance", "GameSettings"."lose_chance" AS "GameSettings_lose_chance", "GameSettings"."has_free_spin" AS "GameSettings_has_free_spin", "GameSettings"."has_bonus_game" AS "GameSettings_has_bonus_game", "GameSettings"."has_jackpot" AS "GameSettings_has_jackpot", "GameSettings"."jackpot_mini" AS "GameSettings_jackpot_mini", "GameSettings"."jackpot_minor" AS "GameSettings_jackpot_minor", "GameSettings"."jackpot_major" AS "GameSettings_jackpot_major", "GameSettings"."jackpot_grand" AS "GameSettings_jackpot_grand", "GameSettings"."max_win_per_spin" AS "GameSettings_max_win_per_spin", "GameSettings"."max_multiplier" AS "GameSettings_max_multiplier", "GameSettings"."promo_multiplier" AS "GameSettings_promo_multiplier", "GameSettings"."promo_mode" AS "GameSettings_promo_mode", "GameSettings"."promo_name" AS "GameSettings_promo_name", "GameSettings"."promo_start" AS "GameSettings_promo_start", "GameSettings"."promo_end" AS "GameSettings_promo_end", "GameSettings"."thumbnail_url" AS "GameSettings_thumbnail_url", "GameSettings"."description" AS "GameSettings_description", "GameSettings"."category" AS "GameSettings_category", "GameSettings"."provider" AS "GameSettings_provider", "GameSettings"."created_at" AS "GameSettings_created_at", "GameSettings"."updated_at" AS "GameSettings_updated_at" FROM "game_settings" "GameSettings" WHERE (("GameSettings"."game_code" = $1)) LIMIT 1',
game-provider-api  |   parameters: [ 'fortunetiger' ],
game-provider-api  |   driverError: error: relation "game_settings" does not exist
game-provider-api  |       at /app/node_modules/pg/lib/client.js:545:17
game-provider-api  |       at process.processTicksAndRejections (node:internal/process/task_queues:95:5)
game-provider-api  |       at async PostgresQueryRunner.query (/app/node_modules/typeorm/driver/postgres/PostgresQueryRunner.js:181:25)
game-provider-api  |       at async SelectQueryBuilder.loadRawResults (/app/node_modules/typeorm/query-builder/SelectQueryBuilder.js:2231:25)
game-provider-api  |       at async SelectQueryBuilder.executeEntitiesAndRawResults (/app/node_modules/typeorm/query-builder/SelectQueryBuilder.js:2079:26)
game-provider-api  |       at async SelectQueryBuilder.getRawAndEntities (/app/node_modules/typeorm/query-builder/SelectQueryBuilder.js:684:29)
game-provider-api  |       at async SelectQueryBuilder.getOne (/app/node_modules/typeorm/query-builder/SelectQueryBuilder.js:711:25)
game-provider-api  |       at async GameSettingsService.syncGamesFromConfig (/app/dist/src/admin/game-settings.service.js:34:30)
game-provider-api  |       at async GameSettingsService.onModuleInit (/app/dist/src/admin/game-settings.service.js:28:9)
game-provider-api  |       at async Promise.all (index 0) {
game-provider-api  |     length: 114,
game-provider-api  |     severity: 'ERROR',
game-provider-api  |     code: '42P01',
game-provider-api  |     detail: undefined,
game-provider-api  |     hint: undefined,
game-provider-api  |     position: '2060',
game-provider-api  |     internalPosition: undefined,
game-provider-api  |     internalQuery: undefined,
game-provider-api  |     where: undefined,
game-provider-api  |     schema: undefined,
game-provider-api  |     table: undefined,
game-provider-api  |     column: undefined,
game-provider-api  |     dataType: undefined,
game-provider-api  |     constraint: undefined,
game-provider-api  |     file: 'parse_relation.c',
game-provider-api  |     line: '1449',
game-provider-api  |     routine: 'parserOpenTable'
game-provider-api  |   },
game-provider-api  |   length: 114,
game-provider-api  |   severity: 'ERROR',
game-provider-api  |   code: '42P01',
game-provider-api  |   detail: undefined,
game-provider-api  |   hint: undefined,
game-provider-api  |   position: '2060',
game-provider-api  |   internalPosition: undefined,
game-provider-api  |   internalQuery: undefined,
game-provider-api  |   where: undefined,
game-provider-api  |   schema: undefined,
game-provider-api  |   table: undefined,
game-provider-api  |   column: undefined,
game-provider-api  |   dataType: undefined,
game-provider-api  |   constraint: undefined,
game-provider-api  |   file: 'parse_relation.c',
game-provider-api  |   line: '1449',
game-provider-api  |   routine: 'parserOpenTable'
game-provider-api  | }
game-provider-api  | 
game-provider-api  | Node.js v20.20.2
cyberlinn@cyberlinn-comp:~/Desktop/slotProject/game-provider$  docker compose up -d --build game-provider
[+] Building 172.6s (17/17) FINISHED                                                     
 => [internal] load local bake definitions                                          0.0s
 => => reading from stdin 621B                                                      0.0s
 => [internal] load build definition from Dockerfile                                0.0s
 => => transferring dockerfile: 1.65kB                                              0.0s
 => [internal] load metadata for docker.io/library/node:20-alpine                  10.7s
 => [internal] load .dockerignore                                                   0.0s
 => => transferring context: 344B                                                   0.0s
 => [base 1/9] FROM docker.io/library/node:20-alpine@sha256:fb4cd12c85ee03686f6af5  0.0s
 => => resolve docker.io/library/node:20-alpine@sha256:fb4cd12c85ee03686f6af5362a0  0.0s
 => [internal] load build context                                                   0.2s
 => => transferring context: 155.66kB                                               0.2s
 => CACHED [base 2/9] WORKDIR /app                                                  0.0s
 => CACHED [base 3/9] RUN apk add --no-cache dumb-init                              0.0s
 => CACHED [base 4/9] COPY package*.json ./                                         0.0s
 => CACHED [base 5/9] RUN npm ci --include=dev                                      0.0s
 => [base 6/9] COPY . .                                                             2.7s
 => [base 7/9] RUN npm run build                                                    8.7s
 => [base 8/9] RUN ls -laR dist/ | head -50                                         0.3s
 => [base 9/9] RUN addgroup -g 1001 -S nodejs &&     adduser -S nestjs -u 1001 &&  61.5s 
 => [production 1/1] RUN npm prune --omit=dev                                      13.3s 
 => exporting to image                                                             74.6s
 => => exporting layers                                                            57.5s
 => => exporting manifest sha256:a68c2bc3e3cf1c15cb4a05286a2cc0409c4367d79c6b57517  0.0s
 => => exporting config sha256:4983038271ee39f3003302e9540a53de8a74adcb8b3c7431da3  0.0s
 => => exporting attestation manifest sha256:882360623ee180774fd7e6d034e4f33637834  0.0s
 => => exporting manifest list sha256:be1f2ba9af9823c78c6e5016568715b586da7d79b72e  0.0s
 => => naming to docker.io/library/game-provider-game-provider:latest               0.0s
 => => unpacking to docker.io/library/game-provider-game-provider:latest           16.9s
 => resolving provenance for metadata file                                          0.0s
[+] Running 4/4
 ✔ game-provider-game-provider    Built                                             0.0s 
 ✔ Container game-provider-db     Healthy                                           5.5s 
 ✔ Container game-provider-redis  Healthy                                           5.5s 
 ✔ Container game-provider-api    Started                                           5.8s 
cyberlinn@cyberlinn-comp:~/Desktop/slotProject/game-provider$  docker compose exec game-provider sh -c 'echo DB_SYNC=$DB_SYNC && env | grep DB_'
DB_SYNC=true
DB_PORT=5432
DB_NAME=game_provider
DB_PASSWORD=gamepass123
DB_SYNC=true
DB_HOST=postgres
DB_USER=gameadmin
cyberlinn@cyberlinn-comp:~/Desktop/slotProject/game-provider$ 