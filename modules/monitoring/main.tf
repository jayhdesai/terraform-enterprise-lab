
resource "azurerm_log_analytics_workspace" "main" {
  name                = var.workspace_name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku               = "PerGB2018"
  retention_in_days = 30

  tags = var.tags
}

# Azure Monitor Agent
resource "azurerm_virtual_machine_extension" "ama_linux" {
  for_each                  = var.vms
  name                      = "AzureMonitorLinuxAgent"
  virtual_machine_id        = each.value.resource_id
  publisher                 = "Microsoft.Azure.Monitor"
  type                      = "AzureMonitorLinuxAgent"
  type_handler_version      = "1.46"
  automatic_upgrade_enabled = true
}

# Linux Data Collection Rule
resource "azurerm_monitor_data_collection_rule" "linux" {
  name                = var.dcr_name
  resource_group_name = var.resource_group_name
  location            = var.location
  kind                = var.dcr_kind
  description         = var.dcr_description

  destinations {
    log_analytics {
      name                  = "law-destination"
      workspace_resource_id = azurerm_log_analytics_workspace.main.id
    }
  }

  data_flow {
    streams      = ["Microsoft-Syslog", "Microsoft-Perf"]
    destinations = ["law-destination"]
  }

  data_sources {
    syslog {
      name           = "linux-syslog"
      streams        = ["Microsoft-Syslog"]
      facility_names = ["auth", "authpriv", "daemon", "syslog"]
      log_levels     = ["Warning", "Error", "Critical", "Alert", "Emergency"]
    }

    performance_counter {
      name                          = "linux-performance"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60

      counter_specifiers = [
        "\\Processor(*)\\% Processor Time",
        "\\Memory(*)\\Available MBytes Memory"
      ]
    }
  }

  tags = var.tags
}

# Associate DCR with Linux VM
resource "azurerm_monitor_data_collection_rule_association" "linux" {
  for_each                = var.vms
  name                    = each.key == "web-01" ? "dcr-association-jay-dev" : "dcr-association-${each.key}"
  target_resource_id      = each.value.resource_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.linux.id
}

# Action Group: Email notifications
resource "azurerm_monitor_action_group" "main" {
  name                = "ag-jay-dev-alerts"
  resource_group_name = var.resource_group_name
  short_name          = "jayalerts"

  email_receiver {
    name                    = "Jay"
    email_address           = var.alert_email_address
    use_common_alert_schema = true
  }

  tags = var.tags
}

# Metric Alert: Azure platform CPU utilization
resource "azurerm_monitor_metric_alert" "vm_cpu" {
  for_each            = var.vms
  name                = each.value.alert_name
  resource_group_name = var.resource_group_name
  scopes              = [each.value.resource_id]
  description         = "Alert when VM average CPU utilization exceeds 80% for 5 minutes."
  severity            = each.value.severity
  enabled             = true
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = each.value.cpu_threshold
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }

  tags = var.tags
}

# Log Alert: Guest OS CPU utilization
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "vm_cpu_log" {
  name                = "alert-jay-dev-vm-cpu-log"
  resource_group_name = var.resource_group_name
  location            = var.location

  display_name = "Jay Dev VM - High CPU (Log Alert)"
  description  = "Detects average guest OS CPU utilization above 80% over 5 minutes."
  enabled      = true
  severity     = 2

  evaluation_frequency = "PT5M"
  window_duration      = "PT5M"
  scopes               = [azurerm_log_analytics_workspace.main.id]

  auto_mitigation_enabled = true

  criteria {
    query = <<-QUERY
      Perf
      | where TimeGenerated > ago(5m)
      | where ObjectName == "Processor"
      | where CounterName == "% Processor Time"
      | where InstanceName == "total"
      | summarize AverageCPU = avg(CounterValue) by _ResourceId
    QUERY

    resource_id_column      = "_ResourceId"
    time_aggregation_method = "Average"
    metric_measure_column   = "AverageCPU"
    operator                = "GreaterThan"
    threshold               = 80

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.main.id]
  }

  tags = var.tags
}

# Alert Processing Rule: Sunday maintenance window
resource "azurerm_monitor_alert_processing_rule_suppression" "sunday_maintenance" {
  name                = "apr-jay-dev-sunday-maintenance"
  resource_group_name = var.resource_group_name
  description         = "Suppress VM alert notifications during the scheduled Sunday maintenance window."
  enabled             = true

  # Target both Dev VMs
  scopes = [for vm in values(var.vms) : vm.resource_id]

  schedule {
    effective_from = "2026-12-20T02:00:00"
    time_zone      = "India Standard Time"

    recurrence {
      weekly {
        days_of_week = ["Sunday"]
        start_time   = "02:00:00"
        end_time     = "03:00:00"
      }
    }
  }

  tags = var.tags
}

moved {
  from = azurerm_virtual_machine_extension.ama_linux
  to   = azurerm_virtual_machine_extension.ama_linux["web-01"]
}

moved {
  from = azurerm_monitor_metric_alert.vm_cpu["dev"]
  to   = azurerm_monitor_metric_alert.vm_cpu["web-01"]
}

moved {
  from = azurerm_monitor_data_collection_rule_association.linux
  to   = azurerm_monitor_data_collection_rule_association.linux["web-01"]
}
