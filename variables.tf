##############################################################################
# Cluster variables
##############################################################################

variable "cluster_id" {
  type        = string
  description = "The ID of the cluster you wish to deploy the agent in."
  nullable    = false
}

variable "cluster_resource_group_id" {
  type        = string
  description = "The resource group ID of the cluster."
  nullable    = false
}

variable "cluster_config_endpoint_type" {
  description = "Specify which type of endpoint to use for for cluster config access: 'default', 'private', 'vpe', 'link'. 'default' value will use the default endpoint of the cluster."
  type        = string
  default     = "default"
  nullable    = false # use default if null is passed in
  validation {
    error_message = "Invalid Endpoint Type! Valid values are 'default', 'private', 'vpe', or 'link'"
    condition     = contains(["default", "private", "vpe", "link"], var.cluster_config_endpoint_type)
  }
}

variable "is_vpc_cluster" {
  description = "Specify true if the target cluster is a VPC cluster, false if it is a classic cluster."
  type        = bool
  default     = true
  nullable    = false
}

variable "rollback_on_failure" {
  description = "Flag to automatically rollback the helm chart on installation failure."
  type        = bool
  default     = true
}

variable "wait_till" {
  description = "To avoid long wait times when you run your Terraform code, you can specify the stage when you want Terraform to mark the cluster resource creation as completed. Depending on what stage you choose, the cluster creation might not be fully completed and continues to run in the background. However, your Terraform code can continue to run without waiting for the cluster to be fully created. Supported values are `MasterNodeReady`, `OneWorkerNodeReady`, `IngressReady` and `Normal`"
  type        = string
  default     = "Normal"
  nullable    = false

  validation {
    error_message = "'wait_till' value must be one of 'MasterNodeReady', 'OneWorkerNodeReady', 'IngressReady' or 'Normal'."
    condition = contains([
      "MasterNodeReady",
      "OneWorkerNodeReady",
      "IngressReady",
      "Normal"
    ], var.wait_till)
  }
}

variable "wait_till_timeout" {
  description = "Timeout for wait_till in minutes."
  type        = number
  default     = 90
  nullable    = false
}

##############################################################################
# Common agent variables
##############################################################################

variable "instance_region" {
  type        = string
  description = "The region of the IBM Cloud Monitoring instance that you want to send metrics to. The region value is used to construct the ingestion and api endpoints. If you are only using the agent for security and compliance monitoring, set this to the region of your IBM Cloud Security and Compliance Center Workload Protection instance. If you have both Cloud Monitoring and Security and Compliance Center Workload Protection instances, the instances must be connected and must be in the same region to use the same agent."
  nullable    = false
}

variable "use_private_endpoint" {
  type        = bool
  description = "Whether send data over a private endpoint or not. To use a private endpoint, you must enable virtual routing and forwarding (VRF) for your account. See https://cloud.ibm.com/docs/account?topic=account-vrf-service-endpoint."
  default     = true
  nullable    = false
}

variable "use_scc_wp_endpoint" {
  type        = bool
  description = "By default an IBM Cloud Monitoring endpoint is used and is constructed from the `instance_region` and `use_private_endpoint` inputs. To use an IBM Cloud Security and Compliance Center Workload Protection endpoint instead, set this to true."
  default     = false
  nullable    = false
}

variable "access_key" {
  type        = string
  description = "Access key used by the agent to communicate with the instance. Either `access_key` or `existing_access_key_secret_name` is required. This value will be stored in a new secret on the cluster if passed. If you want to use this agent for only metrics or metrics with security and compliance, use a manager key scoped to the IBM Cloud Monitoring instance. If you only want to use the agent for security and compliance use a manager key scoped to the Security and Compliance Center Workload Protection instance."
  sensitive   = true
  default     = null
  validation {
    condition = (
      (var.access_key != null && var.access_key != "") ||
      (var.existing_access_key_secret_name != null && var.existing_access_key_secret_name != "")
    )
    error_message = "Either 'access_key' or 'existing_access_key_secret_name' must be provided and non-empty."
  }
}

variable "existing_access_key_secret_name" {
  type        = string
  description = "An alternative to using `access_key`. Specify the name of an existing Kubernetes secret containing the access key in the same namespace that is defined in the `namespace` input. Either `access_key` or `existing_access_key_secret_name` is required."
  default     = null
}

variable "name" {
  description = "The name to give the agent helm release."
  type        = string
  default     = "sysdig-agent"
}

variable "agent_tags" {
  description = "Map of tags to associate to the agent. For example, {\"environment\": \"production\"}. NOTE: Use the `add_cluster_name` boolean variable to add the cluster name as a tag."
  type        = map(string)
  default     = {}
}

variable "add_cluster_name" {
  type        = bool
  description = "If true, configure the agent to associate a tag containing the cluster name. This tag is added in the format `ibm-containers-kubernetes-cluster-name: cluster_name`."
  default     = true
}

variable "namespace" {
  type        = string
  description = "Namespace to deploy the agent to."
  default     = "ibm-observe"
  nullable    = false
}

variable "tolerations" {
  description = "List of tolerations to apply to the agent."
  type = list(object({
    key               = optional(string)
    operator          = optional(string)
    value             = optional(string)
    effect            = optional(string)
    tolerationSeconds = optional(number)
  }))
  default = [{
    operator = "Exists"
    },
    {
      operator = "Exists"
      effect   = "NoSchedule"
      key      = "node-role.kubernetes.io/master"
  }]
}

variable "chart" {
  description = "The name of the Helm chart to deploy. Use `chart_location` to specify helm chart location."
  type        = string
  default     = "sysdig-deploy"
  nullable    = false
}

variable "chart_location" {
  description = "The location of the agent helm chart."
  type        = string
  default     = "https://charts.sysdig.com"
  nullable    = false
}

variable "chart_version" {
  description = "The version of the agent helm chart to deploy."
  type        = string
  # This version is automatically managed by renovate automation - do not remove the registryUrl comment on next line
  default  = "1.126.2" # registryUrl: charts.sysdig.com
  nullable = false
}

variable "image_registry_base_url" {
  description = "The image registry base URL to pull all images from. For example `icr.io` or `quay.io`."
  type        = string
  default     = "icr.io"
  nullable    = false
}

variable "image_registry_namespace" {
  description = "The namespace within the image registry to pull all images from."
  type        = string
  default     = "ext/sysdig"
  nullable    = false
}

variable "agent_image_repository" {
  description = "The image repository to pull the agent image from."
  type        = string
  default     = "agent-slim"
  nullable    = false
}

variable "agent_image_tag_digest" {
  description = "The image tag or digest of agent image to use. If using digest, it must be in the format of `X.Y.Z@sha256:xxxxx`. This version must match the version being used in the `kernel_module_image_digest`."
  type        = string
  # This version is automatically managed by renovate automation - do not remove the datasource comment on next line
  default  = "14.9.1@sha256:2ed47e798b7082642ec0f7028bf176a5b3e626c7b533aa0c75e497c1a6a22f9d" # datasource: icr.io/ext/sysdig/agent-slim
  nullable = false
}

variable "kernel_module_image_digest" {
  description = "The image digest to use for the agent kernel module used by the initContainer. Must be in the format of `X.Y.Z@sha256:xxxxx`. This version must match the version being used in the `agent_image_tag_digest`. Note: Only digest format is supported; image tag is not supported."
  type        = string
  # This version is automatically managed by renovate automation - do not remove the datasource comment on next line
  default  = "14.9.1@sha256:3f86bc26e250bf0ddc9410a03e77519a14619f425a07d8ff972a121cce219cc9" # datasource: icr.io/ext/sysdig/agent-kmodule
  nullable = false
  validation {
    condition     = can(regex("^\\d+\\.\\d+\\.\\d+@sha256:[a-f0-9]{64}$", var.kernel_module_image_digest))
    error_message = "kernel_module_image_digest must be in the format 'X.Y.Z@sha256:xxxxx' (64 hex characters). Only digest format is supported; image tag is not supported."
  }
}

variable "global_image_pull_secrets" {
  type        = list(string)
  description = "List of names of imagePullSecrets to use for pulling agent or cluster shield images. These secrets are used only if `agent_image_pull_secrets` or `cluster_shield_image_pull_secrets` are not specified."
  default     = []
  nullable    = false
}

variable "agent_image_pull_secrets" {
  type        = list(string)
  description = "List of names of imagePullSecrets to use for pulling the agent image. These secrets take precedence over `global_image_pull_secrets`."
  default     = []
  nullable    = false
}

variable "cluster_shield_image_pull_secrets" {
  type        = list(string)
  description = "List of names of imagePullSecrets to use for pulling the cluster shield image. These secrets take precedence over `global_image_pull_secrets`."
  default     = []
  nullable    = false
}

variable "kernel_module_image_repository" {
  description = "The image repository to pull the agent kernel module initContainer image from."
  type        = string
  default     = "agent-kmodule"
  nullable    = false
}

variable "agent_requests_cpu" {
  type        = string
  description = "Specify CPU resource requests for the agent. For more info, see https://cloud.ibm.com/docs/monitoring?topic=monitoring-resource_requirements"
  default     = "1"
}

variable "agent_limits_cpu" {
  type        = string
  description = "Specify CPU resource limits for the agent. For more info, see https://cloud.ibm.com/docs/monitoring?topic=monitoring-resource_requirements"
  default     = "1"
}

variable "agent_requests_memory" {
  type        = string
  description = "Specify memory resource requests for the agent. For more info, see https://cloud.ibm.com/docs/monitoring?topic=monitoring-resource_requirements"
  default     = "1024Mi"
}

variable "agent_limits_memory" {
  type        = string
  description = "Specify memory resource limits for the agent. For more info, see https://cloud.ibm.com/docs/monitoring?topic=monitoring-resource_requirements"
  default     = "1024Mi"
}

variable "enable_universal_ebpf" {
  type        = bool
  description = "Deploy monitoring agent with universal extended Berkeley Packet Filter (eBPF) enabled. It requires kernel version 5.8+. [Learn more](https://github.com/terraform-ibm-modules/terraform-ibm-monitoring-agent/blob/main/solutions/fully-configurable/DA-docs.md#when-to-enable-enable_universal_ebpf)"
  default     = true
}

variable "deployment_tag" {
  type        = string
  description = "Sets a global tag that will be included in the components. It represents the mechanism from where the components have been installed (terraform, local...)."
  default     = "terraform"
}

variable "max_unavailable" {
  type        = string
  description = "The maximum number of pods that can be unavailable during a DaemonSet rolling update. Accepts absolute number or percentage (e.g., '1' or '10%')."
  default     = "1"
  nullable    = false
  validation {
    condition     = can(regex("^\\d+%?$", var.max_unavailable))
    error_message = "max_unavailable must be a positive integer (e.g., '1') or a percentage (e.g., '10%')."
  }
}

variable "max_surge" {
  type        = string
  description = "The number of pods that can be created above the desired amount of daemonset pods during an update. If `max_surge` is set to null, the `max_surge` setting is ignored. The variable accepts absolute number or percentage value(e.g., '1' or '10%')."
  default     = null
  validation {
    condition = (
      var.max_surge == null ||
      can(regex("^\\d+%?$", var.max_surge))
    )
    error_message = "max_surge must be a positive integer (e.g., '1') or a percentage (e.g., '10%'), or null."
  }
}

variable "priority_class_name" {
  type        = string
  description = "The priority class name for the PriorityClasses assigned to the monitoring agent daemonset. If no value is passed, priority class is not used."
  default     = null
}

variable "priority_class_value" {
  type        = number
  nullable    = false
  description = "The numerical priority assigned to PriorityClass, which determines the importance of monitoring agent daemonset pod within the cluster for both scheduling and eviction decisions. The value only applies if a value was passed for `priority_class_name`"
  default     = 10
}

variable "node_selector" {
  type        = map(string)
  nullable    = false
  description = "Map of node selector labels for the DaemonSet pods. Defaults to empty map."
  default     = {}
}

##############################################################################
# Metrics related variables
##############################################################################

variable "blacklisted_ports" {
  type        = list(number)
  description = "To block network traffic and metrics from network ports, pass the list of ports from which you want to filter out any data. For more info, see https://cloud.ibm.com/docs/monitoring?topic=monitoring-change_agent#ports"
  default     = []
}

variable "metrics_filter" {
  type = list(object({
    include = optional(string)
    exclude = optional(string)
  }))
  description = "To filter custom metrics you can specify which metrics to include and exclude. For more info, see https://cloud.ibm.com/docs/monitoring?topic=monitoring-change_kube_agent#change_kube_agent_inc_exc_metrics"
  default     = []
  validation {
    condition = alltrue([
      for item in var.metrics_filter : (
        (
          (!(try(item.include, null) != null && try(item.exclude, null) != null)) &&
          ((try(item.include, null) != null && try(item.include, "") != "") || (try(item.exclude, null) != null && try(item.exclude, "") != ""))
        )
      )
    ])
    error_message = "Each metrics_filter item must specify exactly one of 'include' or 'exclude' with a non-empty value. Empty lists [] are allowed."
  }
}

variable "container_filter" {
  type = list(object({
    type      = string
    parameter = string
    name      = string
  }))
  description = "Customize the agent to exclude containers from metrics collection. For more info, see https://cloud.ibm.com/docs/monitoring?topic=monitoring-change_kube_agent#change_kube_agent_filter_data"
  default     = []
  validation {
    condition     = length(var.container_filter) == 0 || can(regex("^(include|exclude)$", var.container_filter[0].type))
    error_message = "Invalid input for 'container_filter'. Valid options for 'type' are: `include` and `exclude`."
  }
}

variable "prometheus_config" {
  description = "Prometheus configuration for the agent. If you want to enable Prometheus configuration provide the prometheus.yaml file content in `hcl` format. [Learn more](https://github.com/terraform-ibm-modules/terraform-ibm-monitoring-agent/blob/main/solutions/fully-configurable/DA-types.md#prometheus_config)."
  type        = map(any)
  default     = {}
  nullable    = false
}

##############################################################################
# SCC-WP related variables
##############################################################################

variable "enable_host_scanner" {
  type        = bool
  description = "Enable host scanning to detect vulnerabilities and identify the resolution priority based on available fixed versions and severity. Requires a Security and Compliance Center Workload Protection instance to view results."
  default     = true
}

variable "enable_kspm_analyzer" {
  type        = bool
  description = "Enable Kubernetes Security Posture Management (KSPM) analyzer. Requires a Security and Compliance Center Workload Protection instance to view results."
  default     = true
}

variable "enable_app_checks" {
  type        = bool
  description = "Enable application checks to collect metrics from specific applications like MongoDB, Redis, etc. Set to false to reduce error logs in environments where these applications are not present or monitored."
  default     = false
}

variable "enable_jmx" {
  type        = bool
  description = "Enable JMX metrics collection from Java Virtual Machines. Set to false to reduce resource usage and error logs in environments without Java applications."
  default     = false
}

variable "agent_mode" {
  type        = string
  description = "The operational mode for the monitoring agent. [Learn more](https://docs.sysdig.com/en/docs/administration/configure-agent-modes/)."
  default     = null
  validation {
    condition     = var.agent_mode == null ? true : contains(["monitor", "monitor_light", "troubleshooting", "secure_light"], var.agent_mode)
    error_message = "agent_mode must be one of 'monitor', 'monitor_light', 'troubleshooting', 'secure_light', or null."
  }
}

variable "cluster_shield_collector_port" {
  type        = string
  description = "The port used by the cluster-shield collector endpoint. Use '443' for VPE (Virtual Private Endpoint) connections, or '6443' for CSE (Cloud Service Endpoint) connections."
  default     = "6443"
  nullable    = false
  validation {
    condition     = contains(["443", "6443"], var.cluster_shield_collector_port)
    error_message = "`cluster_shield_collector_port` must be either '443' (for VPE) or '6443' (for CSE)."
  }
}

variable "cluster_shield_deploy" {
  type        = bool
  description = "Deploy the Cluster Shield component to provide runtime detection and policy enforcement for Kubernetes workloads. If enabled, a Kubernetes Deployment will be deployed to your cluster using helm."
  default     = true
}

variable "cluster_shield_image_tag_digest" {
  description = "The image tag or digest to pull for the Cluster Shield component. If using digest, it must be in the format of `X.Y.Z@sha256:xxxxx`."
  type        = string
  # This version is automatically managed by renovate automation - do not remove the datasource comment on next line
  default = "1.28.1@sha256:469f6b61e102f7ff6c73bcd201a58f235cb8d546870bf792d5148613fcff0db5" # datasource: icr.io/ext/sysdig/cluster-shield
}

variable "cluster_shield_image_repository" {
  description = "The image repository to pull the Cluster Shield image from."
  type        = string
  default     = "cluster-shield"
}

variable "cluster_shield_requests_cpu" {
  type        = string
  description = "Specify CPU resource requests for the cluster shield pods."
  default     = "500m"
}

variable "cluster_shield_limits_cpu" {
  type        = string
  description = "Specify CPU resource limits for the cluster shield pods."
  default     = "1500m"
}

variable "cluster_shield_requests_memory" {
  type        = string
  description = "Specify memory resource requests for the cluster shield pods."
  default     = "512Mi"
}

variable "cluster_shield_limits_memory" {
  type        = string
  description = "Specify memory resource limits for the cluster shield pods."
  default     = "1536Mi"
}

variable "install_required_binaries" {
  type        = bool
  default     = true
  description = "When set to true, a script will run to check if `kubectl` exists on the runtime and if not attempt to download it from the public internet and install it to /tmp. Set to false to skip running this script."
  nullable    = false
}

variable "affinity" {
  description = "An object to define the affinity for the agents when deployed to the cluster. Only the keys `nodeAffinity`, `podAffinity`, and `podAntiAffinity` are supported. Default to empty configuration."
  type = object({
    nodeAffinity    = optional(any, null)
    podAffinity     = optional(any, null)
    podAntiAffinity = optional(any, null)
  })
  default  = {}
  nullable = false
}
