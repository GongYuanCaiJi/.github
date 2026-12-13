require "yaml"

steps = YAML.load_file(".github/workflows/ci.yml").fetch("jobs").fetch("ci").fetch("steps")
checks = steps.select { |s| s["uses"].to_s.start_with?("lewagon/wait-on-check-action@") }
abort "expected three check slots" unless checks.size == 3

limit_steps = steps.select { |s| s["name"] == "at most three project checks" }
abort "expected single max-checks guard" unless limit_steps.size == 1

abort "unexpected GG_PROJECT_POLICY step" if steps.any? { |s| s["id"] == "project_policy" || s["id"] == "project_receipt" }

checks.each_with_index do |step, index|
  inputs = step.fetch("with")
  abort "wrong slot #{index}" unless inputs.fetch("check-name").include?("[#{index}]")
  allowed = inputs.fetch("allowed-conclusions").to_s.split(",").map(&:strip)
  abort "slot #{index} must allow only success, got #{allowed.inspect}" unless allowed == ["success"]
  %w[skipped neutral failure cancelled].each do |bad|
    abort "slot #{index} must reject #{bad}" if allowed.include?(bad)
  end
end

puts "Verified #{checks.size} project check slots enforce strict success only"
