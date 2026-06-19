require "rails_helper"

RSpec.describe "Home", type: :request do
  describe "GET /" do
    context "when not authenticated" do
      before { get root_path }

      it "returns a successful response" do
        expect(response).to have_http_status(:ok)
      end

      it "renders the index template" do
        expect(response).to render_template(:index)
      end
    end

    context "when authenticated" do
      let(:user) { create(:user) }

      before do
        sign_in user
        get root_path
      end

      it "redirects to dashboard" do
        expect(response).to redirect_to(dashboard_path)
      end
    end
  end
end
