class JsonWebToken
  SECRET_KEY = Rails.application.secret_key_base
  ALGORITHM = 'HS256'.freeze

  def self.encode(payload, exp = 1.hours.from_now)
    payload[:exp] = exp.to_i
    JWT.encode(payload, SECRET_KEY, ALGORITHM)
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY, true, { algorithm: ALGORITHM })
    decoded[0]
  rescue JWT::DecodeError
    nil
  end
end
