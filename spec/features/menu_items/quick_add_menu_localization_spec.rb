# frozen_string_literal: true

# --copyright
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
# ++

require "spec_helper"

RSpec.describe "Quick-add menu localization",
               with_settings: { available_languages: %w[en fa], default_language: "fa" } do
  current_user { create(:admin, language: "en") }

  let(:names) { ["Task", "Milestone", "Summary task", "Feature", "Epic", "User story", "Bug", "Custom review"] }
  let!(:types) { names.map { |name| create(:type, name:) } }
  let!(:project) { create(:project, types:) }

  it "renders Persian labels and unique accessible IDs while retaining creation links" do
    visit home_path

    captions = ["وظیفه", "نقطه عطف", "وظیفهٔ خلاصه", "قابلیت", "اپیک", "داستان کاربر", "خطا", "Custom review"]
    within("#op-app-header--quick-add-menu-list", visible: :all) do
      types.zip(captions).each do |type, caption|
        expect(page).to have_link(caption, href: new_work_package_path(type: type.id), visible: :all)
        id = "quick-add-menu-item--type-#{type.id}"
        expect(page).to have_css("[id='#{id}']", count: 1, visible: :all)
        expect(page).to have_css("a[aria-labelledby='#{id}']", count: 1, visible: :all)
      end
      expect(page).to have_no_link("Task", exact: true, visible: :all)
    end

    visit home_path(ui_language: "en")

    within("#op-app-header--quick-add-menu-list", visible: :all) do
      types.zip(names).each do |type, name|
        expect(page).to have_link(name, href: new_work_package_path(type: type.id), visible: :all)
      end
    end
    expect(types.map { |type| type.reload.name }).to eq(names)
  end

  it "retains project-specific destinations in both interface languages" do
    { fa: "وظیفه", en: "Task" }.each do |language, caption|
      visit project_path(project, ui_language: language)

      within("#op-app-header--quick-add-menu-list", visible: :all) do
        href = new_project_work_packages_path(project_id: project.identifier, type: types.first.id)
        expect(page).to have_link(caption, href:, visible: :all)
      end
    end
  end
end
