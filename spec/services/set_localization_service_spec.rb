# frozen_string_literal: true

require "spec_helper"

RSpec.describe SetLocalizationService,
               with_settings: { available_languages: %w[en fa de], default_language: "fa" } do
  let(:user) { build_stubbed(:user, language: nil) }

  around do |example|
    I18n.with_locale(:en) { example.run }
  end

  shared_examples "a Persian default independent of the browser" do
    [nil, "en", "en-US,en;q=0.9", "de-DE,de;q=0.8,en;q=0.6", "fa", "zz", "*", ",,;q=bogus"].each do |header|
      it "uses Persian with Accept-Language #{header.inspect}" do
        described_class.new(user, header).call

        expect(I18n.locale).to eq :fa
      end
    end
  end

  context "for an anonymous user" do
    let(:user) { build_stubbed(:anonymous) }

    it_behaves_like "a Persian default independent of the browser"
  end

  context "for a user without a language preference" do
    it_behaves_like "a Persian default independent of the browser"
  end

  context "with a saved language preference" do
    it "honors a manually selected English preference despite a Persian browser" do
      user.language = "en"
      described_class.new(user, "fa").call

      expect(I18n.locale).to eq :en
      expect(user.language).to eq "en"
    end

    it "honors a Persian preference despite an English browser" do
      user.language = "fa"
      described_class.new(user, "en-US").call

      expect(I18n.locale).to eq :fa
    end

    it "resolves a supported language prefix" do
      user.language = "EN-us"
      described_class.new(user, "fa").call

      expect(I18n.locale).to eq :en
    end

    it "uses Persian when the saved preference is unsupported" do
      user.language = "zz"
      described_class.new(user, "en").call

      expect(I18n.locale).to eq :fa
    end

    it "uses Persian when the saved preference is blank" do
      user.language = ""
      described_class.new(user, "en").call

      expect(I18n.locale).to eq :fa
    end
  end

  context "with a different explicitly configured instance default",
          with_settings: { default_language: "en" } do
    it "uses that default instead of detecting the browser language" do
      described_class.new(user, "de").call

      expect(I18n.locale).to eq :en
    end
  end
end
