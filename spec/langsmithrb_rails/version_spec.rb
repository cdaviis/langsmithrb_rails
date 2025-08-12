# frozen_string_literal: true

require "spec_helper"

RSpec.describe LangsmithrbRails do
  describe "VERSION" do
    it "has a version number" do
      expect(LangsmithrbRails::VERSION).not_to be_nil
      expect(LangsmithrbRails::VERSION).to be_a(String)
      expect(LangsmithrbRails::VERSION).to match(/^\d+\.\d+\.\d+$/)
    end
  end
end
