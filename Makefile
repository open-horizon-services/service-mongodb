# MongoDB service for Open Horizon edge nodes.
# The container image is provided by the third-party official `mongo` image
# (like service-homeassistant), so there is no local Docker build in this repo.
# Adapted from service-homeassistant/Makefile and the service-mqtt canonical
# Makefile (ARCH detection via `hzn architecture`).

export DOCKER_IMAGE_BASE ?= mongo
export DOCKER_IMAGE_NAME ?= mongodb
export DOCKER_IMAGE_VERSION ?= 7
export DOCKER_VOLUME_NAME ?= mongodb_data

# DockerHub ID of the third party providing the image (usually yours if building and pushing)
export DOCKER_HUB_ID ?= mongo

# The Open Horizon organization ID namespace where you will be publishing the service definition file
export HZN_ORG_ID ?= myorg

# Open Horizon settings for publishing metadata about the service
export DEPLOYMENT_POLICY_NAME ?= deployment-policy-mongodb
export NODE_POLICY_NAME ?= node-policy-mongodb
export SERVICE_NAME ?= service-mongodb
export SERVICE_VERSION ?= 0.0.1

# Default ARCH by asking hzn (as in service-mqtt); fall back to amd64 when hzn is absent
export ARCH ?= $(shell hzn architecture 2>/dev/null || echo amd64)

default: init run

check:
	@echo "====================="
	@echo "ENVIRONMENT VARIABLES"
	@echo "====================="
	@echo "DOCKER_IMAGE_BASE      default: mongo                            actual: ${DOCKER_IMAGE_BASE}"
	@echo "DOCKER_IMAGE_NAME      default: mongodb                          actual: ${DOCKER_IMAGE_NAME}"
	@echo "DOCKER_IMAGE_VERSION   default: 7                                actual: ${DOCKER_IMAGE_VERSION}"
	@echo "DOCKER_VOLUME_NAME     default: mongodb_data                     actual: ${DOCKER_VOLUME_NAME}"
	@echo "DOCKER_HUB_ID          default: mongo                            actual: ${DOCKER_HUB_ID}"
	@echo "HZN_ORG_ID             default: myorg                            actual: ${HZN_ORG_ID}"
	@echo "DEPLOYMENT_POLICY_NAME default: deployment-policy-mongodb        actual: ${DEPLOYMENT_POLICY_NAME}"
	@echo "NODE_POLICY_NAME       default: node-policy-mongodb              actual: ${NODE_POLICY_NAME}"
	@echo "SERVICE_NAME           default: service-mongodb                  actual: ${SERVICE_NAME}"
	@echo "SERVICE_VERSION        default: 0.0.1                            actual: ${SERVICE_VERSION}"
	@echo "ARCH                   default: amd64                            actual: ${ARCH}"
	@echo ""
	@echo "=================="
	@echo "SERVICE DEFINITION"
	@echo "=================="
	@cat service.definition.json | envsubst
	@echo ""

stop:
	@docker rm -f $(DOCKER_IMAGE_NAME) >/dev/null 2>&1 || :

init:
	@docker volume create $(DOCKER_VOLUME_NAME)

run: stop init
	@docker run -d \
	@	--name $(DOCKER_IMAGE_NAME) \
	@	--restart=unless-stopped \
	@	-v $(DOCKER_VOLUME_NAME):/data/db \
	@	-p 27017:27017 \
	@	$(DOCKER_IMAGE_BASE):$(DOCKER_IMAGE_VERSION)

test:
	@docker exec $(DOCKER_IMAGE_NAME) mongosh --quiet --eval "db.adminCommand('ping').ok"

clean: stop
	@docker volume rm $(DOCKER_VOLUME_NAME) >/dev/null 2>&1 || :

distclean: agent-stop remove-deployment-policy remove-service-policy remove-service clean

build:
	@echo "There is no Docker image build process since this container is provided by a third-party from official sources."

push:
	@echo "There is no Docker image push process since this container is provided by a third-party from official sources."

publish: publish-service publish-service-policy publish-deployment-policy

# Pull, not push, Docker image since provided by third party
publish-service:
	@echo "=================="
	@echo "PUBLISHING SERVICE"
	@echo "=================="
	@hzn exchange service publish -O -P --json-file=service.definition.json
	@echo ""

remove-service:
	@echo "=================="
	@echo "REMOVING SERVICE"
	@echo "=================="
	@hzn exchange service remove -f $(HZN_ORG_ID)/$(SERVICE_NAME)_$(SERVICE_VERSION)_$(ARCH)
	@echo ""

publish-service-policy:
	@echo "========================="
	@echo "PUBLISHING SERVICE POLICY"
	@echo "========================="
	@hzn exchange service addpolicy -f service.policy.json $(HZN_ORG_ID)/$(SERVICE_NAME)_$(SERVICE_VERSION)_$(ARCH)
	@echo ""

remove-service-policy:
	@echo "======================="
	@echo "REMOVING SERVICE POLICY"
	@echo "======================="
	@hzn exchange service removepolicy -f $(HZN_ORG_ID)/$(SERVICE_NAME)_$(SERVICE_VERSION)_$(ARCH)
	@echo ""

publish-deployment-policy:
	@echo "============================"
	@echo "PUBLISHING DEPLOYMENT POLICY"
	@echo "============================"
	@hzn exchange deployment addpolicy -f deployment.policy.json $(HZN_ORG_ID)/policy-$(SERVICE_NAME)_$(SERVICE_VERSION)
	@echo ""

remove-deployment-policy:
	@echo "=========================="
	@echo "REMOVING DEPLOYMENT POLICY"
	@echo "=========================="
	@hzn exchange deployment removepolicy -f $(HZN_ORG_ID)/policy-$(SERVICE_NAME)_$(SERVICE_VERSION)
	@echo ""

agent-run:
	@echo "================"
	@echo "REGISTERING NODE"
	@echo "================"
	@hzn register --policy=node.policy.json
	@watch hzn agreement list

agent-stop:
	@echo "==================="
	@echo "UN-REGISTERING NODE"
	@echo "==================="
	@hzn unregister -f
	@echo ""

deploy-check:
	@hzn deploycheck all -t device -B deployment.policy.json --service=service.definition.json --service-pol=service.policy.json --node-pol=node.policy.json

log:
	@echo "========="
	@echo "EVENT LOG"
	@echo "========="
	@hzn eventlog list
	@echo ""
	@echo "==========="
	@echo "SERVICE LOG"
	@echo "==========="
	@hzn service log -f $(SERVICE_NAME)

.PHONY: default stop init run test clean distclean build push publish publish-service publish-service-policy publish-deployment-policy agent-run agent-stop deploy-check check log remove-deployment-policy remove-service-policy remove-service
