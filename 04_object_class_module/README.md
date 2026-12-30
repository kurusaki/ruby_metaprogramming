# 第4回 Object・Class・Module
## Rubyを支える3つのクラスの関係

**Rubyのしくみを理解しよう！**  
**～メタプログラミングの世界から理解するRuby～**

前回の[第3回「クラスもオブジェクト」](../03_classes_are_objects/README.md)では、`Class.class`が`Class`になる理由を確認しました。そのとき、`Class.superclass`の結果は`Module`でした。今回は、クラスを表すClassがなぜModuleを継承しているのかを手がかりに、Object・Class・Moduleの関係を1枚の図に整理します。

📺 **[動画はこちら](https://youtu.be/6G0l4ywk4oY)**

## この回で学ぶこと

- User・Object・BasicObjectの継承関係
- ClassがModuleを継承している意味
- クラスとモジュールの違い
- ObjectとClassの不思議な関係
- define_methodがModuleで定義されていること

## ディレクトリ構成

```text
04_object_class_module/
├── README.md
├── sample1.rb   # 継承元を順番にたどる
├── sample2.rb   # クラスとモジュールの違い
└── sample3.rb   # ObjectとClassの関係
```

## 実行方法

Rubyをインストールした環境で実行します。追加のgemは不要です。以下のコマンドは、このリポジトリのルート（`ruby_metaprogramming`）から実行してください。

```bash
cd 04_object_class_module
ruby sample1.rb
ruby sample2.rb
ruby sample3.rb
```

3本は独立したプログラムです。それぞれ別のRubyプロセスで実行してください。

動作確認環境：Ruby 3.4.9（macOS / arm64-darwin25）。以下の実行結果は、この環境で確認したものです。

## Sample1：継承の階段をたどる

ファイル：[`sample1.rb`](sample1.rb)

```ruby
class User
end

def print_superclasses(start_class)
  current = start_class

  until current.nil?
    puts current
    current = current.superclass
  end
end

puts "--- Userからたどる ---"
print_superclasses(User)

puts "--- Classからたどる ---"
print_superclasses(Class)
```

実行コマンド：

```bash
ruby sample1.rb
```

実行結果：

```text
--- Userからたどる ---
User
Object
BasicObject
--- Classからたどる ---
Class
Module
Object
BasicObject
```

### 継承元がなくなるまでsuperclassを呼ぶ

`superclass`は、クラスの直接の継承元を返すメソッドです。このプログラムでは、継承元を調べ、さらにその継承元を調べる処理を繰り返します。継承元がないクラスでは`nil`が返るので、そこで終了します。

継承元を書かずに定義したUserは、Objectを継承します。そして、Objectの継承元はBasicObjectです。BasicObjectは必要最小限の機能だけを持つクラスで、継承階層の一番上にあります。

一方、ClassはModuleを継承し、ModuleはObjectを継承しています。Userからたどっても、Classからたどっても、途中でObjectに合流します。

```mermaid
flowchart BT
    U["User"] -->|"継承元"| O["Object"]
    C["Class"] -->|"継承元"| M["Module"]
    M -->|"継承元"| O
    O -->|"継承元"| B["BasicObject"]
```

この図の矢印は、`superclass`で調べた継承元を表します。

## Sample2：クラスとモジュールの違い

ファイル：[`sample2.rb`](sample2.rb)

```ruby
class User
end

module Greeting
end

puts "User.class: #{User.class}"
puts "Greeting.class: #{Greeting.class}"
puts "Userはnewできる？: #{User.respond_to?(:new)}"
puts "Greetingはnewできる？: #{Greeting.respond_to?(:new)}"
puts "newを定義しているのは: #{User.method(:new).owner}"
puts "define_methodを定義しているのは: #{User.method(:define_method).owner}"
```

実行コマンド：

```bash
ruby sample2.rb
```

実行結果：

```text
User.class: Class
Greeting.class: Module
Userはnewできる？: true
Greetingはnewできる？: false
newを定義しているのは: Class
define_methodを定義しているのは: Module
```

### クラスはClassの、モジュールはModuleのインスタンス

モジュールは、メソッドや定数をまとめて入れておけるものです。Greetingは「あいさつ」という意味の名前です。

`User.class`は`Class`、`Greeting.class`は`Module`になります。クラスがClassのインスタンスであるように、`module`キーワードで定義したモジュールはModuleのインスタンスです。モジュールもオブジェクトとして扱われます。

### newを使えるのはクラスだけ

`respond_to?`は、そのオブジェクトが、指定したメソッドの呼び出しに応えられるかを調べるメソッドです。Userは`new`でインスタンスを作れますが、Greetingは作れません。

`User.method(:new).owner`は、Userに対して呼び出す`new`がどこで定義されているかを調べています。結果は`Class`です。ModuleのインスタンスであるGreetingには、この`new`がありません。

なお、これは`Greeting`のような個々のモジュールの話です。新しいモジュールを作る`Module.new`は実行できます。Module自身はクラスだからです。

### define_methodはModuleで定義されている

`define_method`は、[第1回](../01_metaprogramming/README.md)で登場した、プログラムでメソッドを作るメソッドです。これを定義しているのは、ClassではなくModuleです。

```text
Module … メソッドや定数をまとめる・メソッドを定義する（define_methodなど）
  ↑ 継承
Class  … Moduleの機能 ＋ インスタンスを作る（new）＋ 継承する（superclass）
```

**クラスは、モジュールの機能に、インスタンスの生成と継承のしくみを加えたもの**と捉えると、ClassがModuleを継承している意味が見えてきます。

ただし、クラスをモジュールとまったく同じように使えるわけではありません。たとえば、クラスを`include`することはできません。

## Sample3：ObjectとClassの不思議な関係

ファイル：[`sample3.rb`](sample3.rb)

```ruby
class User
end

[BasicObject, Object, Module, Class].each do |target|
  puts "#{target}.class: #{target.class}"
  puts "#{target}.superclass: #{target.superclass.inspect}"
end

puts "ObjectはClassのインスタンス？: #{Object.instance_of?(Class)}"
puts "ClassはObjectを継承している？: #{Class < Object}"
puts "UserをObjectとして扱える？: #{User.is_a?(Object)}"
```

実行コマンド：

```bash
ruby sample3.rb
```

実行結果：

```text
BasicObject.class: Class
BasicObject.superclass: nil
Object.class: Class
Object.superclass: BasicObject
Module.class: Class
Module.superclass: Object
Class.class: Class
Class.superclass: Module
ObjectはClassのインスタンス？: true
ClassはObjectを継承している？: true
UserをObjectとして扱える？: true
```

### classとsuperclassを並べてみる

| 対象 | `class` | `superclass` |
| --- | --- | --- |
| `BasicObject` | `Class` | `nil` |
| `Object` | `Class` | `BasicObject` |
| `Module` | `Class` | `Object` |
| `Class` | `Class` | `Module` |

4つともクラスなので、`class`の結果はすべて`Class`です。`superclass`の結果は、Sample1でたどった継承関係と一致します。

### ObjectとClass、どちらが先？

ObjectはClassのインスタンスです。一方、ClassはModuleを経由してObjectを継承しています。`Class < Object`は、ClassがObjectを継承しているかを調べる式で、結果は`true`です。

まるでニワトリと卵のようですが、矛盾ではありません。「どのクラスのインスタンスか」と「何を継承しているか」は、別の関係だからです。

代表的な処理系であるCRubyでは、起動時の準備として、まずBasicObject、Object、Module、Classを用意し、そのあとで、それぞれがClassのインスタンスであるという関係を設定します。この処理は[公式ソース資料のclass.c](https://docs.ruby-lang.org/capi/en/master/d9/d0c/class_8c_source.html)にある`Init_class_hierarchy`で確認できます。開発版の資料のため、実装の詳細は変わることがあります。

### クラスもObjectとして扱える

`User.is_a?(Object)`は`true`です。UserはClassのインスタンスで、ClassはObjectを継承しています。第2回から見てきた「クラスもオブジェクト」が、継承の関係からも確認できます。

## 1枚の図にまとめる

```mermaid
flowchart BT
    U["User"] -->|"継承元"| O["Object"]
    M["Module"] -->|"継承元"| O
    C["Class"] -->|"継承元"| M
    O -->|"継承元"| B["BasicObject"]

    U -.->|".class"| C
    M -.->|".class"| C
    O -.->|".class"| C
    B -.->|".class"| C
    C -.->|".class"| C
```

実線は継承元、点線は`.class`で調べた結果です。迷ったときは、どちらの矢印を見ているのかを確認しましょう。

## メタプログラミングへのつながり

クラス定義の中で`define_method`を使えるのは、クラスがClassのインスタンスで、ClassがModuleの機能を受け継いでいるからです。第9回で扱う`class_eval`も、Moduleで定義されています。Moduleは、メタプログラミングの道具箱のような存在です。

## まとめ

- Userも、Classも、継承元をたどるとObject、BasicObjectに行き着きます。
- ClassはModuleを継承し、インスタンスを作る機能などを加えています。
- 個々のモジュールは、`new`でインスタンスを作れません。
- ObjectはClassのインスタンスで、ClassはObjectを継承しています。
- インスタンスの関係と継承の関係は、分けて考えます。

## シリーズ案内

- 第1回：[メタプログラミングとは？](../01_metaprogramming/README.md) — [公開済み動画](https://youtu.be/0CoLsMNxN-8)
- 第2回：[Rubyはすべてオブジェクト](../02_everything_is_object/README.md) — [公開済み動画](https://youtu.be/Wb56Rch6T6U)
- 第3回：[クラスもオブジェクト](../03_classes_are_objects/README.md) — [公開済み動画](https://youtu.be/FY01axla4uU)
- 第4回：Object・Class・Module（今回） — [公開済み動画](https://youtu.be/6G0l4ywk4oY)
- 第5回：[メソッド探索](../05_method_lookup/README.md) — [公開済み動画](https://youtu.be/iD78dGCltjo)
- [シリーズ全体の学習ロードマップ](../README.md)

## 参考資料

Ruby公式API資料（Ruby 3.4）とCRubyの公式ソース資料を参照しています。確認日：2026年12月25日。

- [Class](https://docs.ruby-lang.org/en/3.4/Class.html)：Classの継承元、superclass
- [Object](https://docs.ruby-lang.org/en/3.4/Object.html)：BasicObjectの継承、is_a?、instance_of?
- [Module](https://docs.ruby-lang.org/en/3.4/Module.html)：モジュールの役割、define_method、class_eval
- [CRuby class.c（開発版）](https://docs.ruby-lang.org/capi/en/master/d9/d0c/class_8c_source.html)：基本クラスの初期化

## CodeBoost Labo

[YouTube：CodeBoost Labo](https://www.youtube.com/@CodeBoostLabo)

**知識は、点ではなく線でつながる。**
