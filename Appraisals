appraise "rails-7-1" do
  gem "rails", "~> 7.1.0"
  gem "json", "< 3" # This Rails passes quirks_mode, which json 3 rejects
  gem "sqlite3", "~> 1.7"
  gem "trilogy"
end

appraise "rails-7-2" do
  gem "rails", "~> 7.2.4"
  gem "sqlite3", "~> 1.7"
  gem "trilogy"
end

appraise "rails-8-0" do
  gem "rails", "~> 8.0.0"
  gem "json", "< 3" # This Rails passes quirks_mode, which json 3 rejects
  gem "sqlite3", "~> 2.0"
  gem "trilogy"
end

appraise "rails-8-1" do
  gem "rails", "~> 8.1.0.beta1"
  gem "sqlite3", "~> 2.0"
  gem "trilogy"
end

appraise "rails-main" do
  gem "rails", github: "rails/rails", branch: "main"
  gem "sqlite3", "~> 2.0"
  gem "trilogy"
end
