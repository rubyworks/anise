testcase Anise::Annotations do

  context "setting and reading" do

    test "an annotation is read back by reference and key" do
      c = Class.new do
        extend Anise::Annotations
        ann :x1, :a=>1
        ann :x1, :b=>2
      end
      c.ann(:x1, :a).assert == 1
      c.ann(:x1, :b).assert == 2
      c.ann(:x1).assert == {:a=>1, :b=>2}
    end

    test "ann is public, so annotations can be set from outside" do
      c = Class.new{ extend Anise::Annotations }
      c.ann :x1, :a=>2
      c.ann(:x1, :a).assert == 2
    end

    test "a reference with no annotations has an empty hash" do
      c = Class.new{ extend Anise::Annotations }
      c.ann(:nothing).assert == {}
    end

    test "a class given before the hash is the :class annotation" do
      c = Class.new do
        extend Anise::Annotations
        ann :foo, Integer
        ann :bar, String, :max=>10
      end
      c.ann(:foo, :class).assert == Integer
      c.ann(:bar).assert == {:class=>String, :max=>10}
    end

    test "anything can be a reference, such as an instance variable's name" do
      c = Class.new do
        extend Anise::Annotations
        ann :@a, :valid => lambda{ |x| x.is_a?(Integer) }
      end
      c.ann(:@a, :valid).call(1).assert == true
      c.ann(:@a, :valid).call("1").assert == false
    end

  end

  context "namespaces" do

    test "a namespace is given after a slash" do
      c = Class.new do
        extend Anise::Annotations
        ann :a, :desc=>"plain"
        ann 'a/cool', :desc=>"Awesome!"
      end
      c.ann(:a, :desc).assert == "plain"
      c.ann('a/cool', :desc).assert == "Awesome!"
      c.ann(:'a/cool').assert == {:desc=>"Awesome!"}
    end

    test "a custom annotator is a class method that adds a namespace" do
      c = Class.new do
        extend Anise::Annotations
        def self.cool(ref, *keys)
          ann "#{ref}/cool", *keys
        end
        cool :a, :desc=>"Awesome!"
      end
      c.cool(:a, :desc).assert == "Awesome!"
      c.ann(:a).assert == {}
    end

  end

  context "inheritance" do

    test "a subclass has its parent's annotations" do
      x = Class.new do
        extend Anise::Annotations
        ann :x1, :a=>1
        ann :x1, :b=>2
      end
      y = Class.new(x)
      y.ann(:x1, :a).assert == 1
      y.ann(:x1, :b).assert == 2
    end

    test "a subclass can override one and keep the rest" do
      x = Class.new do
        extend Anise::Annotations
        ann :foo, :doc=>"hello", :bar=>1
      end
      y = Class.new(x) do
        ann :foo, :class=>String, :doc=>"bye"
      end
      y.ann(:foo).assert == {:doc=>"bye", :bar=>1, :class=>String}
      x.ann(:foo).assert == {:doc=>"hello", :bar=>1}
    end

    test "a module's annotations pass to a class that includes it" do
      m = Module.new do
        extend Anise::Annotations
        ann :foo, :doc=>"from module"
      end
      c = Class.new do
        extend Anise::Annotations
        include m
      end
      c.ann(:foo, :doc).assert == "from module"
    end

    test "a value read from a subclass is the parent's own object" do
      x = Class.new do
        extend Anise::Annotations
        ann :foo, :bar=>[]
      end
      y = Class.new(x)
      y.ann(:foo, :bar) << "1"
      x.ann(:foo, :bar).assert == ["1"]
    end

    test "ann! copies the value first, so the parent's is left alone" do
      x = Class.new do
        extend Anise::Annotations
        ann :foo, :bar=>["1"]
      end
      y = Class.new(x)
      y.ann!(:foo, :bar) << "2"
      y.ann(:foo, :bar).assert == ["1", "2"]
      x.ann(:foo, :bar).assert == ["1"]
    end

  end

  context "the annotation_added callback" do

    test "is called for each annotation, with the reference and namespace" do
      c = Class.new do
        extend Anise::Annotations
        class << self
          attr :calls
          def annotation_added(ref, ns)
            (@calls ||= []) << [ns, ref, ann("#{ref}/#{ns}")]
          end
        end
      end
      c.ann :x1, :a=>1
      c.ann 'x1/doc', :b=>2
      c.calls.assert == [[:ann, :x1, {:a=>1}], [:doc, :x1, {:b=>2}]]
    end

    test "it can be used to give attributes default values" do
      c = Class.new do
        extend Anise::Annotations
        def self.annotation_added(ref, ns)
          return unless ns == :ann
          value = ann(ref, :default) or return
          define_method(ref) do
            name = "@#{ref}"
            instance_variable_set(name, value) unless instance_variable_defined?(name)
            instance_variable_get(name)
          end
        end
        ann :a, :default=>10
      end
      c.new.a.assert == 10
    end

  end

  context "validation, as an example of use" do

    test "an annotation holds the check an instance applies" do
      c = Class.new do
        extend Anise::Annotations
        ann :@a, :valid => lambda{ |x| x.is_a?(Integer) }
        def initialize(a)
          @a = a
        end
        def valid?
          instance_variables.all? do |iv|
            check = self.class.ann(iv)[:valid]
            check.nil? || check.call(instance_variable_get(iv))
          end
        end
      end
      c.new(1).valid?.assert == true
      c.new("1").valid?.assert == false
    end

  end

end

testcase "Anise core extensions" do

  test "they are not loaded by anise itself" do
    out = `#{RbConfig.ruby} -Ilib -e 'require "anise"; print :a.respond_to?(:/)'`
    out.assert == "false"
  end

  test "anise/core_ext lets a namespace be written with a slash" do
    out = `#{RbConfig.ruby} -Ilib -e 'require "anise"; require "anise/core_ext"; class X; extend Anise::Annotations; ann :a/:cool, :d=>1; end; print X.ann(:a/:cool, :d), ("a"/"b")'`
    out.assert == "1a/b"
  end

  test "anise/universal makes annotations available to every class and module" do
    out = `#{RbConfig.ruby} -Ilib -e 'require "anise/universal"; class X; ann :a, :d=>1; end; module M; ann :b, :d=>2; end; print X.ann(:a, :d), M.ann(:b, :d)'`
    out.assert == "12"
  end

end
