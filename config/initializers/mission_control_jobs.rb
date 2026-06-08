if Rails.env.development?
  MissionControl::Jobs.http_basic_auth_enabled = false
end
