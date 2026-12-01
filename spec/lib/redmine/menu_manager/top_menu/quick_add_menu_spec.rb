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

RSpec.describe Redmine::MenuManager::TopMenu::QuickAddMenu, type: :helper do
  let(:english_names) { ["Task", "Milestone", "Summary task", "Feature", "Epic", "User story", "Bug"] }
  let(:persian_names) { ["وظیفه", "نقطه عطف", "وظیفهٔ خلاصه", "قابلیت", "اپیک", "داستان کاربر", "خطا"] }

  def items_for(names)
    types = names.map.with_index { |name, index| instance_double(Type, id: index + 1, name:) }
    allow(helper).to receive(:visible_types).and_return(types)
    helper.send(:work_package_quick_add_items)
  end

  it "shows the standard English types in Persian without changing their identifiers" do
    I18n.with_locale(:fa) do
      items = items_for(english_names)

      expect(items.pluck(:caption)).to eq(persian_names)
      expect(items.pluck(:label_id)).to eq((1..7).map { |id| "quick-add-menu-item--type-#{id}" })
      items.each.with_index(1) do |item, id|
        expect(item[:href]).to eq(new_work_package_path(type: id))
        expect(item[:classes]).to include("__hl_type_#{id}")
      end
    end
  end

  it "shows Persian seeded type names in English when English is selected" do
    I18n.with_locale(:en) do
      expect(items_for(persian_names).pluck(:caption)).to eq(english_names)
    end
  end

  it "preserves the standard names when their stored language matches the interface" do
    { en: english_names, fa: persian_names }.each do |locale, names|
      I18n.with_locale(locale) do
        expect(items_for(names).pluck(:caption)).to eq(names)
      end
    end
  end

  it "preserves custom type names in both languages" do
    names = ["Custom review", "بازبینی اختصاصی"]
    %i[en fa].each do |locale|
      I18n.with_locale(locale) do
        expect(items_for(names).pluck(:caption)).to eq(names)
      end
    end
  end

  it "keeps the project and type in project-specific creation links" do
    project = build_stubbed(:project)
    helper.instance_variable_set(:@project, project)

    I18n.with_locale(:fa) do
      item = items_for(["Bug"]).first

      expect(item[:caption]).to eq("خطا")
      expect(item[:href]).to eq(new_project_work_packages_path(project_id: project.identifier, type: 1))
    end
  end

  it "does not add items when no types are visible" do
    expect(items_for([])).to be_nil
  end
end
