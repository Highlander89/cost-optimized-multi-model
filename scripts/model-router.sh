#!/bin/bash
set -eo pipefail

# Cost-Optimized Model Router
# Routes requests to optimal model based on complexity and cost

WORKSPACE="${1:-$(pwd)}"
CONFIG_FILE="$WORKSPACE/cost-optimization/config/routing-config.json"
mkdir -p "$WORKSPACE/cost-optimization/logs" 2>/dev/null || true
COST_LOG="$WORKSPACE/cost-optimization/logs/cost-history.csv"

# Create cost log if it doesn't exist
if [[ ! -f "$COST_LOG" ]]; then
    echo "date,model,task_type,input_tokens,output_tokens,cost_usd,quality_score,response_time" > "$COST_LOG"
fi

# Default values
TASK_TYPE=""
COMPLEXITY_HINT=""
BUDGET_LIMIT=""
FORCE_MODEL=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --task-type)
            TASK_TYPE="$2"
            shift 2
            ;;
        --complexity)
            COMPLEXITY_HINT="$2"
            shift 2
            ;;
        --budget-limit)
            BUDGET_LIMIT="$2"
            shift 2
            ;;
        --force-model)
            FORCE_MODEL="$2"
            shift 2
            ;;
        --prompt)
            PROMPT="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Function to assess task complexity
assess_complexity() {
    local prompt="$1"
    local task_type="$2"
    
    # Simple heuristics for complexity assessment
    local word_count=$(echo "$prompt" | wc -w)
    local complexity=1
    
    # Adjust based on word count
    if [[ $word_count -gt 100 ]]; then
        ((complexity += 2))
    elif [[ $word_count -gt 50 ]]; then
        ((complexity += 1))
    fi
    
    # Adjust based on task type
    case "$task_type" in
        "formatting"|"basic_analysis"|"data_extraction")
            complexity=$((complexity + 0))
            ;;
        "content_generation"|"research"|"reasoning")
            complexity=$((complexity + 2))
            ;;
        "strategic_planning"|"complex_analysis"|"enterprise_consulting")
            complexity=$((complexity + 4))
            ;;
    esac
    
    # Look for complexity keywords in prompt
    if echo "$prompt" | grep -qi "analyze\|research\|strategy\|plan\|complex\|comprehensive"; then
        ((complexity += 1))
    fi
    
    if echo "$prompt" | grep -qi "enterprise\|business\|consulting\|advanced\|detailed"; then
        ((complexity += 2))
    fi
    
    # Cap at 10
    if [[ $complexity -gt 10 ]]; then
        complexity=10
    fi
    
    echo $complexity
}

# Function to select model tier based on complexity
select_model_tier() {
    local complexity=$1
    
    if [[ $complexity -le 3 ]]; then
        echo "local"
    elif [[ $complexity -le 7 ]]; then
        echo "standard" 
    else
        echo "premium"
    fi
}

# Function to log cost
log_cost() {
    local model="$1"
    local task_type="$2"
    local input_tokens="$3"
    local output_tokens="$4"
    local cost="$5"
    local quality_score="$6"
    local response_time="$7"
    
    echo "$(date -Iseconds),$model,$task_type,$input_tokens,$output_tokens,$cost,$quality_score,$response_time" >> "$COST_LOG"
}

# Main routing logic
main() {
    if [[ -z "${PROMPT:-}" ]]; then
        echo "Error: --prompt required"
        exit 1
    fi
    
    echo "🧠 Analyzing task for optimal model routing..."
    
    # Force specific model if requested
    if [[ -n "$FORCE_MODEL" ]]; then
        echo "🎯 Forcing model: $FORCE_MODEL"
        selected_tier="$FORCE_MODEL"
    else
        # Assess complexity
        if [[ -n "$COMPLEXITY_HINT" ]]; then
            complexity="$COMPLEXITY_HINT"
            echo "💡 Using provided complexity hint: $complexity"
        else
            complexity=$(assess_complexity "$PROMPT" "$TASK_TYPE")
            echo "📊 Assessed complexity: $complexity/10"
        fi
        
        # Select model tier
        selected_tier=$(select_model_tier $complexity)
    fi
    
    echo "🎯 Selected model tier: $selected_tier"
    
    # Start timing
    start_time=$(date +%s.%N)
    
    # Route to appropriate model (placeholder - actual routing would happen here)
    case "$selected_tier" in
        "local")
            echo "🆓 Routing to Local Qwen 3 4B (Cost: $0)"
            model_name="qwen/qwen3-4b"
            estimated_cost=0.0
            ;;
        "standard")
            echo "💰 Routing to Anthropic Sonnet (Cost: ~$0.03-0.15)"
            model_name="anthropic/claude-sonnet-4-20250514"
            estimated_cost=0.05
            ;;
        "premium")
            echo "💎 Routing to Anthropic Opus (Cost: ~$0.15-0.75)"
            model_name="anthropic/claude-opus-4-6"
            estimated_cost=0.25
            ;;
    esac
    
    # Simulate processing (in real implementation, this would call the actual model)
    echo "⏳ Processing request..."
    sleep 1
    
    # Calculate metrics
    end_time=$(date +%s.%N)
    if command -v bc >/dev/null 2>&1; then
        response_time=$(echo "$end_time - $start_time" | bc -l 2>/dev/null || echo "1.0")
    else
        response_time="1.0"
    fi
    
    # Mock response metrics (in real implementation, these would come from the model)
    word_count=$(echo "$PROMPT" | wc -w)
    input_tokens=$((word_count + word_count/3))
    output_tokens=150
    quality_score=0.85
    
    # Log the cost
    log_cost "$model_name" "$TASK_TYPE" "$input_tokens" "$output_tokens" "$estimated_cost" "$quality_score" "$response_time"
    
    echo "✅ Request completed successfully"
    echo "📊 Metrics:"
    echo "   Model: $model_name"
    echo "   Input tokens: $input_tokens"
    echo "   Output tokens: $output_tokens"  
    echo "   Estimated cost: \$$estimated_cost"
    echo "   Response time: ${response_time}s"
    echo "   Quality score: $quality_score"
    
    # Show potential savings
    if [[ "$selected_tier" == "local" ]]; then
        if command -v bc >/dev/null 2>&1; then
            sonnet_cost=$(echo "$input_tokens * 0.003 + $output_tokens * 0.015" | bc -l 2>/dev/null || echo "0.05")
            savings=$(echo "$sonnet_cost - $estimated_cost" | bc -l 2>/dev/null || echo "$sonnet_cost")
        else
            savings="0.05"
        fi
        echo "💰 Saved \$$savings vs Sonnet (100% savings)"
    elif [[ "$selected_tier" == "standard" ]]; then
        if command -v bc >/dev/null 2>&1; then
            opus_cost=$(echo "$input_tokens * 0.015 + $output_tokens * 0.075" | bc -l 2>/dev/null || echo "0.25")
            savings=$(echo "$opus_cost - $estimated_cost" | bc -l 2>/dev/null || echo "0.20")
            savings_percent=$(echo "scale=0; $savings * 100 / $opus_cost" | bc -l 2>/dev/null || echo "80")
        else
            savings="0.20"
            savings_percent="80"
        fi
        echo "💰 Saved \$$savings vs Opus (${savings_percent}% savings)"
    fi
}

# Run main function
main "$@"