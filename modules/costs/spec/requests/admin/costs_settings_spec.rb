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

require "spec_helper"

RSpec.describe "Cost currency settings", :skip_csrf, type: :rails_request do
  let(:admin) { create(:admin) }

  before do
    login_as(admin)
  end

  it "defaults to Iranian rial" do
    expect(Settings::Definition[:costs_currency].default).to eq("ریال")
    expect(Settings::Definition[:costs_currency].allowed).to eq(["ریال"])
  end

  it "offers only rial in the currency selector" do
    get "/admin/costs"

    expect(response).to have_http_status(:success)
    selector = page.find('select[name="settings[costs_currency]"]')
    expect(selector.all("option").pluck(:value)).to eq(["ریال"])
  end

  it "saves rial as the currency" do
    patch "/admin/costs", params: { settings: { costs_currency: "ریال" } }

    expect(response).to redirect_to(action: :show)
    expect(Setting.costs_currency).to eq("ریال")
  end

  it "rejects a different currency submitted directly" do
    Setting.costs_currency = "ریال"

    patch "/admin/costs", params: { settings: { costs_currency: "USD" } }

    expect(Setting.costs_currency).to eq("ریال")
    expect(flash[:error]).to be_present
  end

  it "changes the unit of existing budgets without changing their amounts" do
    budget = create(:budget, :with_base_amount)
    original_attributes = budget.reload.attributes
    Setting.costs_currency = "EUR"

    patch "/admin/costs", params: { settings: { costs_currency: "ریال" } }

    expect(budget.reload.attributes).to eq(original_attributes)
    expect(ApplicationController.helpers.number_to_currency(budget.base_amount)).to include("ریال")
  end
end
