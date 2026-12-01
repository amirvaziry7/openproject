# frozen_string_literal: true

#-- copyright
# OpenProject is an open source project management software.
# Copyright (C) the OpenProject GmbH
#
# This program is free software; you can redistribute it and/or
# modify it under the terms of the GNU General Public License version 3.
#
# OpenProject is a fork of ChiliProject, which is a fork of Redmine. The copyright follows:
# Copyright (C) 2006-2013 Jean-Philippe Lang
# Copyright (C) 2010-2013 the ChiliProject Team
#
# This program is free software; you can redistribute it and/or
# modify it under the terms of the GNU General Public License
# as published by the Free Software Foundation; either version 2
# of the License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.
#
# See COPYRIGHT and LICENSE files for more details.
#++

require "rails_helper"

RSpec.describe Homescreen::Blocks::Welcome, type: :component do
  subject(:component) { described_class.new }

  def welcome(locale)
    Source::SeedDataLoader.new(locale:, only: "welcome").seed_data.lookup("welcome")
  end

  around do |example|
    I18n.with_locale(:fa) { example.run }
  end

  context "with the original English seeded welcome" do
    before do
      allow(Setting).to receive_messages(
        welcome_title: "Welcome to OpenProject!",
        welcome_text: welcome(:en).lookup("text").gsub(OpenProject::Info.app_name, "OpenProject")
      )
    end

    it "renders the Persian welcome without changing stored settings" do
      render_inline(component)

      expect(page).to have_text(welcome(:fa).lookup("title"))
      expect(page).to have_no_text("Welcome to OpenProject")
      expect(page).to have_no_text("Core features and use cases")
      expect(Setting.welcome_title).to eq("Welcome to OpenProject!")
    end

    it "renders English when the interface is explicitly English" do
      I18n.with_locale(:en) do
        expect(component.title).to eq(welcome(:en).lookup("title"))
        expect(component.text).to eq(welcome(:en).lookup("text"))
      end
    end
  end

  it "translates the current seeded welcome in either direction" do
    %i[en fa].each do |source_locale|
      allow(Setting).to receive_messages(welcome_title: welcome(source_locale).lookup("title"),
                                         welcome_text: welcome(source_locale).lookup("text"))
      %i[en fa].each do |target_locale|
        I18n.with_locale(target_locale) do
          expect(component.title).to eq(welcome(target_locale).lookup("title"))
          expect(component.text).to eq(welcome(target_locale).lookup("text"))
        end
      end
    end
  end

  it "preserves the administrator's custom title and text" do
    text = "#{welcome(:en).lookup('text')}\nCustom administrator notice"
    allow(Setting).to receive_messages(welcome_title: "Custom workspace", welcome_text: text)

    expect(component.title).to eq("Custom workspace")
    expect(component.text).to eq(text)
  end
end
