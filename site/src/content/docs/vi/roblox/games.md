---
title: Trò chơi Roblox
description: Chạy truyện cho từng người chơi trên máy chủ và hiển thị trên máy khách.
sidebar:
  order: 2
---

`InkRoblox` chạy một truyện cho mỗi người chơi trên máy chủ. Máy khách nhận các dòng và lựa chọn của lượt hiện tại rồi gửi lại một lựa chọn. Build model bằng `rojo build roblox.project.json -o InkRoblox.rbxm` và đặt vào `ReplicatedStorage`.

## Máy chủ

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Một dự án do plugin Studio lưu, hoặc bất kỳ truyện đã biên dịch nào ở dạng JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Bắt đầu từ knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` chạy cho từng người chơi. Hãy gắn các hàm và hàm theo dõi ở đó. Toàn bộ tùy chọn nằm trong [tham chiếu API](../../reference/server/#options).

## Máy khách

```luau
local InkRoblox = game:GetService("ReplicatedStorage"):WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local DialogueView = require(InkRoblox.DialogueView)

local client
local view = DialogueView.new({
	parent = game:GetService("Players").LocalPlayer.PlayerGui,
	onChoose = function(index)
		client:Choose(index)
	end,
})
client = Client.new({
	onTurn = function(turn)
		view:Show(turn)
	end,
	onStop = function()
		view:Hide()
	end,
})
```

[`DialogueView`](../dialogue/) là một giao diện mẫu. Để dùng giao diện của riêng bạn, hãy hiển thị `turn.lines` và `turn.choices` trong đó.

## Lượt

Một lượt gồm tất cả các dòng cho đến các lựa chọn tiếp theo, hoặc cho đến hết nội dung. Cuộc hội thoại kết thúc bằng một lượt không có lựa chọn. `server:Start` không có đường dẫn sẽ tiếp tục từ chỗ truyện đang dừng.

Để thay đổi truyện giữa các lượt, hãy dùng `server:GetStory(player)`, ví dụ trong `onTurn`:

```luau
server:GetStory(player).variablesState.trips = 3
```

## Bản lưu

Truyền một data store để lưu truyện của từng người chơi:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

Máy chủ lưu mỗi phút một lần, khi người chơi rời đi và khi máy chủ đóng. Khi người chơi đang ở trên một máy chủ, các máy chủ khác không thể tải cùng bản lưu đó. `server:Save(player)` lưu ngay lập tức.

## Giới hạn và kiểm tra

- Truyện đã biên dịch và trạng thái luôn nằm trên máy chủ. Máy khách chỉ có thể gửi số thứ tự lượt của mình và chỉ số của một lựa chọn, trung bình tối đa 5 lần mỗi giây, và tối đa 10 lần liên tiếp trong thời gian ngắn.
- Tất cả các truyện cộng lại dùng tối đa khoảng 4 mili giây mỗi khung hình.
- Một lượt dừng lại sau 2 giây xử lý hoặc 500 dòng. Khi đó truyện quay về lượt gần nhất của nó, và `onError` nhận được lý do.
- Văn bản do người chơi nhập phải đi qua bộ lọc văn bản của Roblox trước khi truyện hiển thị cho người khác.

## Ví dụ

Place ví dụ có hai nhân vật, một cửa hàng, một vật phẩm trong ba lô, âm thanh gõ chữ và một camera đi theo người nói:

```sh
rojo build example.project.json -o example.rbxl
```

Mở place trong Studio và nhấn Play. Các script của place nằm trong thư mục [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example).
