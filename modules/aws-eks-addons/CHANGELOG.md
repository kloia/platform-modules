# Changelog

## [0.10.0](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.9.1...aws-eks-addons-v0.10.0) (2026-12-23)


### Features

* **aws-eks-addons:** optional load balancer attributes for the nginx connector ALBs ([#484](https://github.com/kloia/platform-modules/issues/484)) ([b0e531e](https://github.com/kloia/platform-modules/commit/b0e531e017654055758194d62f1b03c5b8e5edd5))

## [0.9.1](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.9.0...aws-eks-addons-v0.9.1) (2026-11-18)


### Bug Fixes

* **aws-eks-addons:** pass session_name to the karpenter submodule provider ([#465](https://github.com/kloia/platform-modules/issues/465)) ([788fa46](https://github.com/kloia/platform-modules/commit/788fa463caf0aa830517f18cad92595f65c2bad6))

## [0.9.0](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.8.0...aws-eks-addons-v0.9.0) (2026-11-18)


### Features

* **eks:** optional session_name for cluster token and provider role sessions ([#458](https://github.com/kloia/platform-modules/issues/458)) ([d8b7491](https://github.com/kloia/platform-modules/commit/d8b74914ca094aca7762f3d8b892ee823f82dfb0))

## [0.8.0](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.7.1...aws-eks-addons-v0.8.0) (2026-09-02)


### Features

* update aws eks-addons modules for tagging standard ([#346](https://github.com/kloia/platform-modules/issues/346)) ([66ac2b5](https://github.com/kloia/platform-modules/commit/66ac2b524d4799247d5d52e389c2be0cb215b6b8))

## [0.7.1](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.7.0...aws-eks-addons-v0.7.1) (2026-07-13)


### Bug Fixes

* **eks-addons:** stop nginx ingress stripping ALB annotations ([#334](https://github.com/kloia/platform-modules/issues/334)) ([5136278](https://github.com/kloia/platform-modules/commit/5136278eab1375b8221cab3de88c0c9fc7201f18))

## [0.7.0](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.6.0...aws-eks-addons-v0.7.0) (2026-07-10)


### Features

* support optional ALB tags and nginx controller pod labels ([#332](https://github.com/kloia/platform-modules/issues/332)) ([a972aeb](https://github.com/kloia/platform-modules/commit/a972aeb74f16a30cf6682816d9730753bc1231cb))

## [0.6.0](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.5.0...aws-eks-addons-v0.6.0) (2026-01-26)


### Features

* **eks-addons:** add notification configuration ([#298](https://github.com/kloia/platform-modules/issues/298)) ([f5fb552](https://github.com/kloia/platform-modules/commit/f5fb552a7c3f5094a4d472665c99b5a696d2e817))

## [0.5.0](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.4.0...aws-eks-addons-v0.5.0) (2025-11-03)


### Features

* **eks-addons:** add version variables for cert manager, metrics server, trivy, rancher, and argo workflow ([#287](https://github.com/kloia/platform-modules/issues/287)) ([3bb7df6](https://github.com/kloia/platform-modules/commit/3bb7df63443c6d255a615b4dc6f811de1c24a401))

## [0.4.0](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.3.0...aws-eks-addons-v0.4.0) (2025-10-30)


### Features

* **eks-addons:** parameterize ingress Nginx helm chart version ([#286](https://github.com/kloia/platform-modules/issues/286)) ([d4f33b2](https://github.com/kloia/platform-modules/commit/d4f33b28d5db10f6b1ff2a62b97995163f31e42c))

## [0.3.0](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.2.0...aws-eks-addons-v0.3.0) (2025-07-03)


### Features

* **eks-addons:** internal alb output value added if exists ([#270](https://github.com/kloia/platform-modules/issues/270)) ([6f0d468](https://github.com/kloia/platform-modules/commit/6f0d468532c3a805dde1e164e0fa14d6631a40d6))

## [0.2.0](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.1.1...aws-eks-addons-v0.2.0) (2025-02-11)


### Features

* add conditional internal alb ([#258](https://github.com/kloia/platform-modules/issues/258)) ([0372aac](https://github.com/kloia/platform-modules/commit/0372aacdd2ebb7f502104d6fc30d4dcfbc39e510))

## [0.1.1](https://github.com/kloia/platform-modules/compare/aws-eks-addons-v0.1.0...aws-eks-addons-v0.1.1) (2024-05-28)


### Bug Fixes

* **eks-addons:** add ingress annotation dependency ([#231](https://github.com/kloia/platform-modules/issues/231)) ([f08c673](https://github.com/kloia/platform-modules/commit/f08c673e4e5493f9bc9f9dc9e07251027f058f53))

## 0.1.0 (2024-05-10)


### Features

* import previous modules ([#153](https://github.com/kloia/platform-modules/issues/153)) ([126a74f](https://github.com/kloia/platform-modules/commit/126a74f8430ca971e61740f72de776dee210bb55))
