class CacheService
  def initialize
    @redis = Redis.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"))
  rescue StandardError => e
    Rails.logger.warn("[CacheService] Redis unavailable, using memory fallback: #{e.message}")
    @memory_store = {}
  end

  def fetch(key, ttl: 1.hour)
    value = read(key)
    return value if value.present?

    data = yield if block_given?
    return nil if data.nil?

    write(key, data, ttl: ttl)
    data
  end

  def read(key)
    if @redis
      value = @redis.get(key)
      value.present? ? JSON.parse(value) : nil
    elsif @memory_store
      entry = @memory_store[key]
      return nil unless entry

      if entry[:expires_at] && entry[:expires_at] < Time.current
        @memory_store.delete(key)
        return nil
      end
      entry[:value]
    end
  rescue StandardError => e
    Rails.logger.error("[CacheService] Read error: #{e.message}")
    nil
  end

  def write(key, data, ttl: 1.hour)
    if @redis
      @redis.setex(key, ttl.to_i, data.to_json)
    elsif @memory_store
      @memory_store[key] = {
        value: data,
        expires_at: Time.current + ttl
      }
    end
  rescue StandardError => e
    Rails.logger.error("[CacheService] Write error: #{e.message}")
  end

  def delete(key)
    @redis ? @redis.del(key) : @memory_store&.delete(key)
  rescue StandardError => e
    Rails.logger.error("[CacheService] Delete error: #{e.message}")
  end

  def clear
    @redis ? @redis.flushdb : @memory_store&.clear
  rescue StandardError => e
    Rails.logger.error("[CacheService] Clear error: #{e.message}")
  end
end
