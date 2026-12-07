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

  describe "GET /choices" do
    it "料理ごとの選択回数が正しく集計されること" do
      user = create(:user)

      katsudon = create(:dish, name: "カツ丼",
                              cuisine: "和食", main_dish: "米")

      udon = create(:dish, name: "うどん",
                          cuisine: "和食", main_dish: "麺")

      sign_in user

      3.times do
        post choices_path, params: { dish_id: katsudon.id }
      end

      post choices_path, params: { dish_id: udon.id }

      get choices_path

      expect(response).to have_http_status(:success)

      chart_counts = response.body.match(/data:\s*(\[\d+(?:,\s*\d+)*\])/)[1]

      expect(JSON.parse(chart_counts)).to contain_exactly(3, 1)
    end

    it "グラフの料理名と選択回数が正しく対応していること" do
      user = create(:user)
    
      katsudon = create(:dish, name: "カツ丼",
                              cuisine: "和食", main_dish: "米")
    
      udon = create(:dish, name: "うどん",
                          cuisine: "和食", main_dish: "麺")
    
      sign_in user
    
      3.times do
        post choices_path, params: { dish_id: katsudon.id }
      end
    
      post choices_path, params: { dish_id: udon.id }
    
      get choices_path
    
      expect(response).to have_http_status(:success)
    
      chart_labels = JSON.parse(
        response.body.match(/labels:\s*(\[[^\]]*\])/)[1]
      )
    
      chart_counts = JSON.parse(
        response.body.match(/data:\s*(\[\d+(?:,\s*\d+)*\])/)[1]
      )
    
      expect(chart_labels.zip(chart_counts).to_h).to eq({
        "カツ丼" => 3,
        "うどん" => 1
      })
    end

    it "食事履歴がない場合に適切なメッセージが表示されること" do
      user = create(:user)
    
      sign_in user
    
      get choices_path
    
      expect(response).to have_http_status(:success)
      expect(response.body).to include("まだランチの記録がありません。")
      expect(response.body).to include("記録が増えるとここにグラフが表示されます")
      expect(response.body).not_to include('<canvas id="lunchChart"')
    end
  end
end
