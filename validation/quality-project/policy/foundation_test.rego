package main_test

import data.main
import rego.v1

test_valid_lab_with_lab_id if {
	count(main.deny) == 0 with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "lab",
		"project_id": "ecel-aws-001",
		"owner": "responsible-engineer",
		"environment": "lab",
		"cost_center": "ecel-learning",
		"region": "us-east-1",
		"data_classification": "synthetic",
		"budget_usd": 5,
		"lab_id": "aws-001",
	}
}

test_reject_lab_without_lab_id if {
	"lab_id is required for project_type 'lab'" in main.deny with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "lab",
		"project_id": "ecel-aws-001",
		"owner": "responsible-engineer",
		"environment": "lab",
		"cost_center": "ecel-learning",
		"region": "us-east-1",
		"data_classification": "synthetic",
		"budget_usd": 5,
	}
}

test_valid_enterprise_without_lab_id if {
	count(main.deny) == 0 with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "enterprise",
		"project_id": "ecel-ai-gateway-enterprise",
		"owner": "platform-engineering",
		"environment": "staging",
		"cost_center": "ai-platform",
		"region": "eastus2",
		"data_classification": "synthetic",
		"budget_usd": 50,
	}
}

test_valid_platform_multiregional if {
	count(main.deny) == 0 with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "platform",
		"project_id": "ecel-shared-platform",
		"owner": "platform-engineering",
		"environment": "prod",
		"cost_center": "core-platform",
		"regions": ["us-east-1", "eastus2"],
		"data_classification": "synthetic",
		"budget_usd": 100,
	}
}

test_valid_module_catalog_without_artificial_region_or_budget if {
	count(main.deny) == 0 with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "module-catalog",
		"project_id": "ecel-modules",
		"owner": "platform-engineering",
		"data_classification": "synthetic",
	}
}

test_reject_unknown_project_type if {
	"Invalid or missing project_type" in main.deny with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "sandbox",
		"project_id": "ecel-sandbox",
		"owner": "platform-engineering",
		"data_classification": "synthetic",
	}
}

test_reject_empty_metadata_fail_closed if {
	count(main.deny) > 0 with input as {}
}

test_reject_legacy_v1_without_permissive_fallback if {
	"Unsupported or missing schema_version (expected integer 2)" in main.deny with input as {
		"program": "ECEL",
		"environment": "lab",
		"data_classification": "synthetic",
		"owner": "responsible-engineer",
		"cost_center": "learning",
		"lab_id": "aws-001",
		"budget_usd": 1,
		"region": "us-east-1",
	}
}

test_reject_non_synthetic_in_module_catalog if {
	"Only synthetic data is allowed" in main.deny with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "module-catalog",
		"project_id": "ecel-modules",
		"owner": "platform-engineering",
		"data_classification": "confidential",
	}
}

test_reject_artificial_lab_id_on_enterprise if {
	"lab_id is allowed only for project_type 'lab'" in main.deny with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "enterprise",
		"project_id": "ecel-ai-gateway-enterprise",
		"owner": "platform-engineering",
		"environment": "dev",
		"cost_center": "ai-platform",
		"region": "eastus2",
		"data_classification": "synthetic",
		"budget_usd": 20,
		"lab_id": "fake-lab",
	}
}

test_reject_zero_budget_on_deployment if {
	"Budget must be positive for deployment profiles" in main.deny with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "enterprise",
		"project_id": "ecel-ai-gateway-enterprise",
		"owner": "platform-engineering",
		"environment": "dev",
		"cost_center": "ai-platform",
		"region": "eastus2",
		"data_classification": "synthetic",
		"budget_usd": 0,
	}
}

test_reject_conflicting_region_and_regions if {
	"Deployment profiles require exactly one of non-empty 'region' or unique non-empty 'regions' list" in main.deny with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "platform",
		"project_id": "ecel-shared-platform",
		"owner": "platform-engineering",
		"environment": "dev",
		"cost_center": "core-platform",
		"region": "us-east-1",
		"regions": ["us-east-1", "eastus2"],
		"data_classification": "synthetic",
		"budget_usd": 10,
	}
}

test_reject_duplicate_regions if {
	"Deployment profiles require exactly one of non-empty 'region' or unique non-empty 'regions' list" in main.deny with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "enterprise",
		"project_id": "ecel-ai-gateway",
		"owner": "platform-engineering",
		"environment": "dev",
		"cost_center": "ai-platform",
		"regions": ["us-east-1", "us-east-1"],
		"data_classification": "synthetic",
		"budget_usd": 10,
	}
}

test_reject_invalid_project_id_and_empty_owner if {
	res := main.deny with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "module-catalog",
		"project_id": "Invalid_ID",
		"owner": "   ",
		"data_classification": "synthetic",
	}
	"project_id must be lowercase kebab-case (3-64 chars)" in res
	"Missing or invalid common string attribute: owner" in res
}

test_reject_lab_id_on_module_catalog if {
	"lab_id is allowed only for project_type 'lab'" in main.deny with input as {
		"schema_version": 2,
		"program": "ECEL",
		"project_type": "module-catalog",
		"project_id": "ecel-modules",
		"owner": "platform-engineering",
		"data_classification": "synthetic",
		"lab_id": "FOUNDATION",
	}
}
