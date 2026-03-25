<p align="center">
  <a href="http://nestjs.com/" target="blank"><img src="https://nestjs.com/img/logo-small.svg" width="120" alt="Nest Logo" /></a>
</p>

[circleci-image]: https://img.shields.io/circleci/build/github/nestjs/nest/master?token=abc123def456
[circleci-url]: https://circleci.com/gh/nestjs/nest

  <p align="center">A progressive <a href="http://nodejs.org" target="_blank">Node.js</a> framework for building efficient and scalable server-side applications.</p>
    <p align="center">
<a href="https://www.npmjs.com/~nestjscore" target="_blank"><img src="https://img.shields.io/npm/v/@nestjs/core.svg" alt="NPM Version" /></a>
<a href="https://www.npmjs.com/~nestjscore" target="_blank"><img src="https://img.shields.io/npm/l/@nestjs/core.svg" alt="Package License" /></a>
<a href="https://www.npmjs.com/~nestjscore" target="_blank"><img src="https://img.shields.io/npm/dm/@nestjs/common.svg" alt="NPM Downloads" /></a>
<a href="https://circleci.com/gh/nestjs/nest" target="_blank"><img src="https://img.shields.io/circleci/build/github/nestjs/nest/master" alt="CircleCI" /></a>
<a href="https://discord.gg/G7Qnnhy" target="_blank"><img src="https://img.shields.io/badge/discord-online-brightgreen.svg" alt="Discord"/></a>
<a href="https://opencollective.com/nest#backer" target="_blank"><img src="https://opencollective.com/nest/backers/badge.svg" alt="Backers on Open Collective" /></a>
<a href="https://opencollective.com/nest#sponsor" target="_blank"><img src="https://opencollective.com/nest/sponsors/badge.svg" alt="Sponsors on Open Collective" /></a>
  <a href="https://paypal.me/kamilmysliwiec" target="_blank"><img src="https://img.shields.io/badge/Donate-PayPal-ff3f59.svg" alt="Donate us"/></a>
    <a href="https://opencollective.com/nest#sponsor"  target="_blank"><img src="https://img.shields.io/badge/Support%20us-Open%20Collective-41B883.svg" alt="Support us"></a>
  <a href="https://twitter.com/nestframework" target="_blank"><img src="https://img.shields.io/twitter/follow/nestframework.svg?style=social&label=Follow" alt="Follow us on Twitter"></a>
</p>
  <!--[![Backers on Open Collective](https://opencollective.com/nest/backers/badge.svg)](https://opencollective.com/nest#backer)
  [![Sponsors on Open Collective](https://opencollective.com/nest/sponsors/badge.svg)](https://opencollective.com/nest#sponsor)-->

## Description

This service exposes a small job-orchestration API that can launch multiple native-job simulators concurrently, track their status in memory, retry failures once, and expose basic success correlations via `GET /stats`.

[Nest](https://github.com/nestjs/nest) framework TypeScript starter repository.

## Project setup

```bash
$ npm install
```

## Job API

Base URL: `http://localhost:44444`

### OpenAPI (Swagger)

With the server running:

- **Interactive UI (Try it out):** `http://localhost:44444/api`
- **OpenAPI JSON:** `http://localhost:44444/api-json`

Job arguments are "CLI-like" tokens. The simulator understands:
- `--workMs=<number>`: watchdog baseline timeout (default: `60000`)
- `--cache=on|enabled`: toggles a success boost in the simulator
- `--mode=secure`: toggles a small success influence in the simulator
- `--hang=1`: forces the job to sleep past the watchdog timeout (demonstrates watchdog + retry)

Job statuses:
- `queued`, `running`, `retrying`, `completed`, `crashed`

### POST /jobs

Starts (or queues) a new job.

Request body:
```json
{
  "jobName": "kpi-export-prod-01",
  "arguments": ["--mode=secure", "--cache=on", "--workMs=900"]
}
```

### GET /jobs

Returns all submitted jobs and their current status (including attempt history).

### GET /stats

Returns correlation-style insights between job characteristics and terminal outcomes (completed vs crashed). Each pattern includes **success** lift (`lift` vs `overallSuccessRate`) and **speed**: `meanLastAttemptDurationMs`, `medianLastAttemptDurationMs`, `p95LastAttemptDurationMs`, `p99LastAttemptDurationMs`, and `durationLiftMs` (pattern mean minus global mean; positive = slower).

Top-level counters include `totalJobs`, **`aliveJobs`** (still `queued` / `running` / `retrying`), and `analyzedJobs` (terminal jobs used for success-rate and duration aggregates).

Response also includes global last-attempt duration aggregates:

- `overallMeanLastAttemptDurationMs`, `overallMedianLastAttemptDurationMs`, `overallP95LastAttemptDurationMs`, `overallP99LastAttemptDurationMs`

Current characteristics include:
- `jobNameContainsProd` (job name indicates `prod` vs `stage`)
- `cacheEnabled` (request enables cache simulation)
- `modeIsSecure` (request uses secure mode)
- `hangRequested` (request requests a simulated hang)
- `workMsGte2000` (long-running jobs by `workMs` threshold)
- PID-based and runtime-derived correlations:
  - `pidEven`, `pidMod4Eq0`, `pidMod10_0_4`, `pidMod10_5_9`
  - `workerSlotEq0`, `workerSlotNonZero` (logical “core” = worker slot)
  - `launchHourNight`, `launchHourBusiness`
  - `hadRetry`, `lastAttemptTimedOut`, `lastAttemptDurationMsGte2000`, `lastAttemptDurationMsGte10000`, `lastAttemptDurationMsGte30000`, `lastAttemptDurationMsGte45000`
  - CPU-load buckets (simulated, derived deterministically from jobId+attempt):
    - `cpuLoadLow`, `cpuLoadMid`, `cpuLoadHigh`
    - `cpuHighAndLastTimedOut` (CPU high and the last attempt timed out)

## Compile and run the project

```bash
# development
$ npm run start

# watch mode
$ npm run start:dev

# production mode
$ npm run start:prod
```

Docker image and Ubuntu deploy steps: see [DOCKER.md](./DOCKER.md).

## Run tests

```bash
# unit tests
$ npm run test

# e2e tests
$ npm run test:e2e

# test coverage
$ npm run test:cov
```

## Deployment

When you're ready to deploy your NestJS application to production, there are some key steps you can take to ensure it runs as efficiently as possible. Check out the [deployment documentation](https://docs.nestjs.com/deployment) for more information.

If you are looking for a cloud-based platform to deploy your NestJS application, check out [Mau](https://mau.nestjs.com), our official platform for deploying NestJS applications on AWS. Mau makes deployment straightforward and fast, requiring just a few simple steps:

```bash
$ npm install -g @nestjs/mau
$ mau deploy
```

With Mau, you can deploy your application in just a few clicks, allowing you to focus on building features rather than managing infrastructure.

## Resources

Check out a few resources that may come in handy when working with NestJS:

- Visit the [NestJS Documentation](https://docs.nestjs.com) to learn more about the framework.
- For questions and support, please visit our [Discord channel](https://discord.gg/G7Qnnhy).
- To dive deeper and get more hands-on experience, check out our official video [courses](https://courses.nestjs.com/).
- Deploy your application to AWS with the help of [NestJS Mau](https://mau.nestjs.com) in just a few clicks.
- Visualize your application graph and interact with the NestJS application in real-time using [NestJS Devtools](https://devtools.nestjs.com).
- Need help with your project (part-time to full-time)? Check out our official [enterprise support](https://enterprise.nestjs.com).
- To stay in the loop and get updates, follow us on [X](https://x.com/nestframework) and [LinkedIn](https://linkedin.com/company/nestjs).
- Looking for a job, or have a job to offer? Check out our official [Jobs board](https://jobs.nestjs.com).

## Support

Nest is an MIT-licensed open source project. It can grow thanks to the sponsors and support by the amazing backers. If you'd like to join them, please [read more here](https://docs.nestjs.com/support).

## Stay in touch

- Author - [Kamil Myśliwiec](https://twitter.com/kammysliwiec)
- Website - [https://nestjs.com](https://nestjs.com/)
- Twitter - [@nestframework](https://twitter.com/nestframework)

## License

Nest is [MIT licensed](https://github.com/nestjs/nest/blob/master/LICENSE).
