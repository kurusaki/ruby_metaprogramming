# 第5回 メソッド探索
## Rubyはメソッドをどこから見つけてくる？

**Rubyのしくみを理解しよう！**  
**～メタプログラミングの世界から理解するRuby～**

前回の[第4回「Object・Class・Module」](../04_object_class_module/README.md)では、3つのクラスの関係を1枚の図に整理しました。では、メソッドを呼び出したとき、Rubyはその図のどこからメソッドを見つけてくるのでしょうか。今回は、Rubyがメソッドを探す道順である「メソッド探索」を確認します。

📺 **[動画はこちら](https://youtu.be/iD78dGCltjo)**

## この回で学ぶこと

- メソッドが見つかるまでの順番
- オーバーライドで、どちらのメソッドが使われるか
- ancestorsとsuperclassの違い
- classやputsがKernelで定義されていること
- superの動き
- NoMethodErrorになるまでの流れ

## ディレクトリ構成

```text
05_method_lookup/
├── README.md
├── sample1.rb   # 見つかるまで継承元をたどる
├── sample2.rb   # ancestorsで探す順番を調べる
└── sample3.rb   # superと、見つからなかったとき
```

## 実行方法

Rubyをインストールした環境で実行します。追加のgemは不要です。以下のコマンドは、このリポジトリのルート（`ruby_metaprogramming`）から実行してください。

```bash
cd 05_method_lookup
ruby sample1.rb
ruby sample2.rb
ruby sample3.rb
```

3本は独立したプログラムです。それぞれ別のRubyプロセスで実行してください。

動作確認環境：Ruby 3.4.9（macOS / arm64-darwin25）。以下の実行結果は、この環境で確認したものです。

## Sample1：見つかるまで階段を上る

ファイル：[`sample1.rb`](sample1.rb)

```ruby
class User
  def greet
    "こんにちは！"
  end

  def role
    "一般ユーザー"
  end
end

class Admin < User
  def role
    "管理者"
  end
end

admin = Admin.new

puts "admin.role: #{admin.role}"
puts "admin.greet: #{admin.greet}"
puts "roleが見つかった場所: #{admin.method(:role).owner}"
puts "greetが見つかった場所: #{admin.method(:greet).owner}"
```

実行コマンド：

```bash
ruby sample1.rb
```

実行結果：

```text
admin.role: 管理者
admin.greet: こんにちは！
roleが見つかった場所: Admin
greetが見つかった場所: User
```

### 最初に見つかったメソッドを使う

AdminはUserを継承し、`role`だけを定義し直しています。`greet`はUserにしかありません。

`admin.role`を呼び出すと、Rubyはまず、adminのクラスであるAdminを調べます。ここに`role`があるので、探すのをやめて、そのメソッドを使います。Userの`role`は使われません。

`admin.greet`の場合、Adminには`greet`がありません。そこで継承元のUserを調べ、見つかった`greet`を使います。`owner`は、メソッドがどこで定義されているかを調べるメソッドです。結果から、`role`はAdmin、`greet`はUserで見つかったことが分かります。

```mermaid
flowchart BT
    A["Admin<br>roleあり・greetなし"] -->|"次に探す"| U["User<br>greetあり・roleあり"]
```

`role`はAdminで見つかるので、Userまでは探しに行きません。`greet`は、次のUserで見つかります。

継承元のメソッドを、同じ名前で定義し直すことを**オーバーライド**と呼びます。Userの`role`が消えたわけではありません。先に見つかるAdminの`role`が使われています。

## Sample2：ancestorsで探す順番を調べる

ファイル：[`sample2.rb`](sample2.rb)

```ruby
class User
end

class Admin < User
end

admin = Admin.new

puts "--- 探す順番 ---"
puts Admin.ancestors

puts "--- 見つかった場所 ---"
puts "class: #{admin.method(:class).owner}"
puts "puts: #{admin.method(:puts).owner}"
puts "equal?: #{admin.method(:equal?).owner}"

puts "--- Kernelの正体 ---"
puts "Kernel.class: #{Kernel.class}"
puts "Object.superclass: #{Object.superclass}"
```

実行コマンド：

```bash
ruby sample2.rb
```

実行結果：

```text
--- 探す順番 ---
Admin
User
Object
Kernel
BasicObject
--- 見つかった場所 ---
class: Kernel
puts: Kernel
equal?: BasicObject
--- Kernelの正体 ---
Kernel.class: Module
Object.superclass: BasicObject
```

### ancestorsは、メソッドを探す道順

`ancestors`は「祖先」という意味で、メソッドを探す順番に、クラスとモジュールを並べて返します。Adminの場合は、Admin、User、Object、Kernel、BasicObjectの順です。

UserにもAdminにもメソッドを定義していませんが、`class`や`puts`を使えます。`owner`で調べると、どちらもKernelで定義されていました。同じオブジェクトかどうかを調べる`equal?`は、BasicObjectで定義されています。

### Kernelは、Objectが取り込んでいるモジュール

`Kernel.class`の結果は`Module`です。Kernelはクラスではなくモジュールで、Objectがこれを取り込んでいます。そのため、Objectの次にKernelが探されます。

一方、`superclass`はクラスの継承元だけを返すので、`Object.superclass`は`BasicObject`です。前回、`superclass`で継承元をたどったときに、Kernelが出てこなかったのはこのためです。

```mermaid
flowchart BT
    A["Admin"] -->|"次に探す"| U["User"]
    U -->|"次に探す"| O["Object"]
    O -->|"次に探す"| K["Kernel<br>（モジュール）"]
    K -->|"次に探す"| B["BasicObject"]
```

この図の矢印は、メソッドを探す順番を表します。継承元の矢印ではありません。KernelはObjectの継承元ではなく、Objectが取り込んでいるモジュールです。

モジュールを取り込む`include`や、クラスより先に探される位置に置く`prepend`は、第6回で扱います。

## Sample3：superと、見つからなかったとき

ファイル：[`sample3.rb`](sample3.rb)

```ruby
class User
  def introduce
    "ユーザーです。"
  end
end

class Admin < User
  def introduce
    super + "管理者でもあります。"
  end
end

admin = Admin.new

puts admin.introduce

begin
  admin.fly
rescue NoMethodError => error
  puts "エラー: #{error.class}"
  puts error.message
end
```

実行コマンド：

```bash
ruby sample3.rb
```

実行結果：

```text
ユーザーです。管理者でもあります。
エラー: NoMethodError
undefined method 'fly' for an instance of Admin
```

### superは、道順の「次」から探す

`super`は、今のメソッドがある場所の次から、同じ名前のメソッドを探して呼び出します。この例では、Adminの次のUserで`introduce`が見つかります。Userの結果に「管理者でもあります。」をつなげているため、2つの文が続けて表示されます。

### 最後まで見つからないとNoMethodErrorになる

`fly`は、どこにも定義していないメソッドです。Admin、User、Object、Kernel、BasicObjectの順に探しても見つからず、`NoMethodError`が発生します。

正確には、メソッドが見つからなかった場合、Rubyは同じ順番で`method_missing`というメソッドを探します。今回の例では、BasicObjectにある既定の`method_missing`が見つかり、これが`NoMethodError`を発生させます。`method_missing`の使い方は、第10回で扱います。

なお、エラーメッセージの文面は、Rubyのバージョンによって異なります。

## 前回の図につなげる

```mermaid
flowchart LR
    X["admin"] -.->|".class"| A["Admin"]
    A -->|"次に探す"| U["User"]
    U -->|"次に探す"| O["Object"]
    O -->|"次に探す"| K["Kernel"]
    K -->|"次に探す"| B["BasicObject"]
```

点線は`.class`で調べた結果、実線はメソッドを探す順番です。まず点線を1歩進んでオブジェクトのクラスへ行き、そこから`ancestors`の順に進みます。

クラスのメソッドを呼び出すときも、考え方は同じです。`User.new`なら、UserのクラスであるClassへ進み、そこで`new`が見つかります。`define_method`は、Classの次のModuleで見つかります。

ただし、Rubyには、クラスを調べる前に確かめる場所がもう1つあります。オブジェクト専用のメソッドを置く「特異クラス」です。今回の例では特異クラスにメソッドを定義していないため、結果は変わりません。詳しくは第7回で扱います。

## メタプログラミングへのつながり

メタプログラミングでは、プログラムでメソッドを作ったり、モジュールを取り込んだりします。このとき、メソッドを道順のどこに置くかによって、先に見つかるか、後で見つかるかが変わります。

どこで定義されたのか分からないメソッドに出会ったときは、`owner`と`ancestors`が、しくみを読み解く手がかりになります。

## まとめ

- メソッドは、オブジェクトのクラスから順に探し、最初に見つかったものを使います。
- 探す順番は、`ancestors`で調べられます。
- `ancestors`には、クラスだけでなく、取り込んだモジュールも含まれます。
- `super`は、道順の「次」から同じ名前のメソッドを探します。
- 最後まで見つからないと、`NoMethodError`が発生します。

## シリーズ案内

- 第1回：[メタプログラミングとは？](../01_metaprogramming/README.md) — [公開済み動画](https://youtu.be/0CoLsMNxN-8)
- 第2回：[Rubyはすべてオブジェクト](../02_everything_is_object/README.md) — [公開済み動画](https://youtu.be/Wb56Rch6T6U)
- 第3回：[クラスもオブジェクト](../03_classes_are_objects/README.md) — [公開済み動画](https://youtu.be/FY01axla4uU)
- 第4回：[Object・Class・Module](../04_object_class_module/README.md) — [公開済み動画](https://youtu.be/6G0l4ywk4oY)
- 第5回：メソッド探索（今回）— [公開済み動画](https://youtu.be/iD78dGCltjo)
- 第6回：Moduleのしくみ — 予定
- [シリーズ全体の学習ロードマップ](../README.md)

## 参考資料

Ruby公式の資料（Ruby 3.4）を参照しています。確認日：2026年12月30日。

- [Calling Methods（Method Lookup）](https://docs.ruby-lang.org/en/3.4/syntax/calling_methods_rdoc.html)：メソッドを探す順番、見つからなかったときのmethod_missing
- [Module](https://docs.ruby-lang.org/en/3.4/Module.html)：ancestors
- [Kernel](https://docs.ruby-lang.org/en/3.4/Kernel.html)：Objectが取り込んでいるモジュール、puts
- [BasicObject](https://docs.ruby-lang.org/en/3.4/BasicObject.html)：equal?、method_missing

## CodeBoost Labo

[YouTube：CodeBoost Labo](https://www.youtube.com/@CodeBoostLabo)

**知識は、点ではなく線でつながる。**
