---
title: Trang web này
description: Phát triển tài liệu và playground.
sidebar:
  order: 5
---

Trang web được xây dựng bằng [Astro](https://astro.build) và [Starlight](https://starlight.astro.build). Cần có Node 22.12 trở lên và [pnpm](https://pnpm.io).

```sh
cd site
pnpm install
pnpm dev
```

| Lệnh | Mục đích |
| --- | --- |
| `pnpm dev` | Chạy trang web trên máy tính của bạn và cập nhật theo thay đổi của các trang |
| `pnpm build` | Ghi trang web vào `site/dist` |
| `pnpm test` | Chạy engine của playground, đồng thời kiểm tra các bản dịch và các liên kết của trang web đã build |
| `pnpm run deploy` | Build, kiểm thử và phát hành trang web. Dành cho người bảo trì, sau khi chạy `pnpm wrangler login` |

## Các trang

- Các bài hướng dẫn nằm trong `site/src/content/docs`.
- Các trang trong `reference` được `tools/reference.mjs` viết ra từ các kiểu và chú thích trong `modules/ink/src`, `modules/roblox/src` và `modules/ink/index.d.ts`. Hãy sửa chú thích ở đó, không sửa trang. Chạy `pnpm prepare-files` để viết lại các trang này.
- Liên kết đến các trang khác bằng địa chỉ tương đối, như `../../guides/play/`.

## Bản dịch

Trang web có các ngôn ngữ của Roblox Studio. Tham chiếu API chỉ có bằng tiếng Anh.

- Các trang của mỗi ngôn ngữ nằm trong một thư mục riêng, như `site/src/content/docs/ja`. Trang chưa có bản dịch được hiển thị bằng tiếng Anh.
- Văn bản của phần đầu trang, phần chân trang và playground nằm trong `site/src/content/i18n`.
- Các truyện của playground nằm trong `site/src/playground/examples`.
- Các thuật ngữ của ink, như knot và divert, được giữ bằng tiếng Anh. Mã giống nhau ở mọi ngôn ngữ, trừ phần chú thích.
- Nếu bạn sửa một trang tiếng Anh, hãy sửa cả các bản dịch của trang đó. `node tools/translations.mjs ja` so sánh tiêu đề, mã, liên kết và danh sách của một ngôn ngữ với các trang tiếng Anh.

Các bản dịch được tạo bằng AI và chưa được người bản ngữ xem lại. Mọi góp ý chỉnh sửa đều được hoan nghênh.

## Playground

`tools/engine.mjs` ghép các module của `modules/ink/src` với bản build web chính thức của Luau thành một script. Bản build web được tải về một lần và đối chiếu với checksum. Một worker trong trình duyệt dùng script này để biên dịch và chơi truyện, rồi lặp lại các lựa chọn sau mỗi thay đổi.
