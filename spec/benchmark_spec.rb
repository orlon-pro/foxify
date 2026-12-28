# frozen_string_literal: true

require "benchmark"
require "digest"

RSpec.describe Foxify do
  describe "benchmarks" do
    let(:chunk_size) { 1024 * 1024 * 4 }

    it "matches Digest::SHA256 and reports timings" do
      our_digest = nil
      standard_digest = nil
      file = `which ruby`.chomp
      our_sha256 = Benchmark.measure do
        t = Foxify::ResumableSHA256.new
        input = File.new(file)
        until input.eof?
          chunk = input.read(chunk_size)
          t.update chunk
        end
        our_digest = t.hexdigest
      end

      standard = Benchmark.measure do
        d = Digest::SHA256.new
        input = File.new(file)
        until input.eof?
          chunk = input.read(chunk_size)
          d.update chunk
        end
        standard_digest = d.hexdigest
      end

      expect(our_digest).to eq(standard_digest)
      puts "Foxify: #{our_sha256}"
      puts "Digest: #{standard}"
    end
  end
end
