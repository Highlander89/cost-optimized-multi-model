#!/bin/bash
set -eo pipefail

echo "💰 Installing Cost-Optimized Multi-Model Routing..."
echo "Preparing 70%+ cost savings for your OpenClaw deployment"

# Get workspace directory
WORKSPACE="${1:-$(pwd)}"
if [[ ! -d "$WORKSPACE" ]]; then
    echo "❌ Workspace directory not found: $WORKSPACE"
    exit 1
fi

echo "📁 Installing to: $WORKSPACE"

# Create cost tracking directory structure
echo "🏗️  Creating cost optimization structure..."
mkdir -p "$WORKSPACE/cost-optimization/logs"
mkdir -p "$WORKSPACE/cost-optimization/reports"
mkdir -p "$WORKSPACE/cost-optimization/config"

# Copy configuration files
echo "⚙️  Installing routing configuration..."
cp config/routing-config.json "$WORKSPACE/cost-optimization/config/"
cp config/model-costs.json "$WORKSPACE/cost-optimization/config/"
cp config/complexity-rules.yaml "$WORKSPACE/cost-optimization/config/"

# Copy cost tracking scripts
echo "📊 Installing cost tracking system..."
cp scripts/log-cost.sh "$WORKSPACE/cost-optimization/"
cp scripts/cost-report.sh "$WORKSPACE/cost-optimization/"
cp scripts/model-router.sh "$WORKSPACE/cost-optimization/"

# Create cost tracking database
echo "💾 Initializing cost tracking database..."
touch "$WORKSPACE/cost-optimization/logs/cost-history.csv"
echo "date,model,task_type,input_tokens,output_tokens,cost_usd,quality_score,response_time" > "$WORKSPACE/cost-optimization/logs/cost-history.csv"

# Copy example configurations
echo "📋 Installing example configurations..."
cp examples/enterprise-routing.json "$WORKSPACE/cost-optimization/config/enterprise-routing.example.json"
cp examples/department-budgets.json "$WORKSPACE/cost-optimization/config/department-budgets.example.json"

# Make scripts executable
chmod +x scripts/*.sh

# Create initial cost report
echo "📈 Generating initial cost baseline..."
bash scripts/init-cost-baseline.sh "$WORKSPACE"

echo "✅ Cost-Optimized Multi-Model Routing installed successfully!"
echo ""
echo "💡 Estimated savings: 70%+ of current OpenClaw API costs"
echo ""
echo "🚀 Quick Start:"
echo "  1. Configure API keys: bash scripts/configure-models.sh"
echo "  2. Set up local model: bash scripts/setup-local-model.sh"
echo "  3. Enable smart routing: bash scripts/enable-smart-routing.sh"
echo "  4. Test system: bash scripts/test-model-routing.sh"
echo ""
echo "📊 Monitor savings: bash scripts/cost-report.sh --current-month"
echo "📖 Documentation: docs/setup-guide.md"
echo "🏢 Enterprise support: support@sapconet.co.za"