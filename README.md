# service-mongodb

![license](https://img.shields.io/github/license/open-horizon-services/service-mongodb) ![architecture](https://img.shields.io/badge/architecture-x86,_arm64-green) ![Contributors](https://img.shields.io/github/contributors/open-horizon-services/service-mongodb.svg)

This is an Open Horizon service definition to deploy [MongoDB](https://www.mongodb.com/) on an edge node. It uses the official third-party `mongo` container image (default tag `7`, overridable via `DOCKER_IMAGE_VERSION`), so there is no image build in this repository. Data is persisted in the `mongodb_data` Docker volume mounted at `/data/db`, and clients connect on port 27017.

## Prerequisites

**Management Hub:** [Install the Open Horizon Management Hub](https://open-horizon.github.io/quick-start) or have access to an existing hub in order to publish this service and register your edge node. You may also choose to use a downstream commercial distribution based on Open Horizon, such as IBM's Edge Application Manager. If you'd like to use the Open Horizon community hub, you may [apply for a temporary account](https://wiki.lfedge.org/display/LE/Open+Horizon+Management+Hub+Developer+Instance) and have credentials sent to you.

**Edge Node:** You will need an x86 computer running Linux or macOS, or a Raspberry Pi computer (arm64) running Raspberry Pi OS or Ubuntu to run MongoDB deployed by Open Horizon. You will need to install the Open Horizon agent software, anax, on the edge node and register it with a hub.

**Local test without Open Horizon:** Only Docker is required to run the container locally (`make init`, `make run`, `make test`).

**Optional utilities to install:** With `brew` on macOS, `apt-get` on Ubuntu or Raspberry Pi OS, `yum` on Fedora, install `gcc`, `make`, `git`, `jq`, `curl`, `net-tools`.

## Installation

Clone the `service-mongodb` GitHub repo from a terminal prompt on the edge node and enter the folder where the artifacts were copied.

  NOTE: This assumes that `git` has been installed on the edge node.

  ``` shell
  git clone https://github.com/open-horizon-services/service-mongodb.git
  cd service-mongodb
  ```

Run `make init` to create the data volume, then `make run` to start MongoDB locally (`mongo:7` on port 27017). Run `make test` to confirm the server responds to a ping via `mongosh` inside the container. Run `make stop` to halt it and `make clean` to remove the data volume.

Confirm that you have the Open Horizon agent installed by using the CLI to check the version:

  ``` shell
  hzn version
  ```

  If it returns "Command not found", then the Open Horizon agent is not installed. If it returns a version for the CLI but not the agent, then the agent is installed but not running. You may run it with `systemctl horizon start` on Linux or `horizon-container start` on macOS.

## Usage

To manually run MongoDB locally as a test, enter `make` (creates the volume and runs the container). Connect to it at `mongodb://localhost:27017/`. When you are done, run `make stop`.

To publish the service to the hub, enter `make publish` (publishes `service.definition.json`, `service.policy.json`, and `deployment.policy.json`), then `make agent-run` to register your node. When installation is complete and an agreement has been formed, exit the watch command with Control-C.

Note: by default no root user/password is configured (`MONGO_INITDB_ROOT_USERNAME` / `MONGO_INITDB_ROOT_PASSWORD` are not set in the service definition), so the database runs without authentication. Set those variables in your own deployment if you need authentication; this simple scaffolding intentionally does not invent credentials.

## Advanced Details

### Debugging

The Makefile includes several targets to assist you in inspecting what is happening:

`make log` to see both the event logs and the service logs.

`make check` to see the values in your environment variables and how they compare to the default values. It will also show the service definition file with those values filled in.

`make deploy-check` to see if the properties and constraints that you've configured match each other to potentially form an agreement.

`make test` to ping the MongoDB server inside the container to confirm that it is running.

### All Makefile targets

* `default` - init and run
* `init` - create the `mongodb_data` Docker volume
* `run` - manually run the MongoDB container locally as a test
* `check` - view current settings and the substituted service definition
* `stop` - halt a locally-run container
* `test` - ping mongod via `mongosh` inside the container
* `clean` - stop the container and remove its data volume
* `distclean` - clean AND unregister the node and remove the service files from the hub
* `build` - N/A (image is provided by a third party from official sources)
* `push` - N/A (image is provided by a third party from official sources)
* `publish` - publish service definition, service policy, and deployment policy
* `publish-service` - publish `service.definition.json` to the hub
* `remove-service` - remove the service definition from the hub
* `publish-service-policy` / `remove-service-policy` - publish/remove `service.policy.json`
* `publish-deployment-policy` / `remove-deployment-policy` - publish/remove `deployment.policy.json`
* `agent-run` - register your agent's `node.policy.json` with the hub
* `agent-stop` - unregister your agent with the hub
* `deploy-check` - confirm a registered agent is compatible with the service and deployment
* `log` - check the agent event logs

### Files

| File | Purpose |
| ---- | ------- |
| `service.definition.json` | Open Horizon service definition (`mongo` image, port 27017/tcp, `/data/db` volume bind) |
| `service.policy.json`, `deployment.policy.json`, `node.policy.json` | Horizon policy templates (`purpose == database`) |
| `LICENSE` | Apache License 2.0 |
| `MAINTAINERS.md` | Repository maintainers |

### Authors

* [Troy Fine](https://github.com/t-fine) (troy.fine@ibm.com)
* [John Walicki](https://github.com/johnwalicki) (walicki@us.ibm.com)

See [MAINTAINERS.md](MAINTAINERS.md) for the authoritative maintainer list.
