# frozen_string_literal: true

require "rails_helper"

RSpec.describe OpenProject::Common::SubmenuComponent, type: :component do
  let(:available_item) do
    OpenProject::Menu::MenuItem.new(title: "All work packages", href: "/work_packages", selected: true, count: 3)
  end
  let(:unavailable_item) do
    OpenProject::Menu::MenuItem.new(
      title: "Shared work packages",
      href: "/premium",
      selected: false,
      show_enterprise_icon: true
    )
  end
  let(:group) { OpenProject::Menu::MenuGroup.new(header: nil, children: [available_item, unavailable_item]) }
  let(:groups) { [group] }

  subject(:rendered_component) do
    render_inline(described_class.new(sidebar_menu_items: groups))
  end

  it "shows available links and omits unavailable upsell links" do
    expect(rendered_component).to have_link("All work packages", href: "/work_packages")
    expect(rendered_component).to have_no_link("Shared work packages")
    expect(rendered_component).to have_css("a.selected", count: 1)
    expect(rendered_component).to have_css("li", count: 1)
  end

  it "does not mutate the original menu data" do
    rendered_component

    expect(group.children).to eq([available_item, unavailable_item])
  end

  context "with a named group containing only unavailable links" do
    let(:groups) do
      [group, OpenProject::Menu::MenuGroup.new(header: "Locked views", children: [unavailable_item])]
    end

    it "omits the empty group and retains the available navigation" do
      expect(rendered_component).to have_link("All work packages")
      expect(rendered_component).to have_no_text("Locked views")
    end
  end

  context "with no available links" do
    let(:groups) { [OpenProject::Menu::MenuGroup.new(header: "Locked views", children: [unavailable_item])] }

    it "does not render an empty sidebar" do
      expect(rendered_component.to_html).to be_empty
    end
  end

  context "with no supplied menu" do
    let(:groups) { nil }

    it "does not render" do
      expect(rendered_component.to_html).to be_empty
    end
  end
end
