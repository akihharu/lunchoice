require 'rails_helper'

RSpec.describe "Choices", type: :request do
  describe "POST /choices" do
    it "ログインユーザーが選択した料理を記録できること" do
      user = create(:user)
      dish = create(:dish, name: "カツ丼",
                          cuisine: "和食", main_dish: "米")

      sign_in user

      expect {
        post choices_path, params: { dish_id: dish.id }
      }.to change { user.choices.where(dish: dish).count }.by(1)

      expect(response).to redirect_to(choices_path)
    end

    it "選択時点の大カテゴリが正しく保存されること" do
      user = create(:user)
      dish = create(:dish, name: "カツ丼",
                          cuisine: "和食", main_dish: "米")
    
      sign_in user
    
      post choices_path, params: { dish_id: dish.id }
    
      choice = user.choices.find_by!(dish: dish)
    
      expect(choice.cuisin_at_choice).to eq("和食")
    end

    it "選択時点の主食カテゴリが正しく保存されること" do
      user = create(:user)
      dish = create(:dish, name: "カツ丼",
                          cuisine: "和食", main_dish: "米")
    
      sign_in user
    
      post choices_path, params: { dish_id: dish.id }
    
      choice = user.choices.find_by!(dish: dish)
    
      expect(choice.main_dish_at_choice).to eq("米")
    end
  end
end
