# RELEASE HISTORY

## Unreleased (0.8.0)

Anise is brought up to date, for Ruby 3.1 and up.

Changes:

* An attribute's `:default` annotation is now its default value:
  `attr :list, :default=>[]`. Each object gets its own copy; a Proc is
  called in the object for the value. (#1)
* `Symbol#/` and `String#/` are no longer added by `require 'anise'`.
  To write `ann :ref/:ns`, add `require 'anise/core_ext'`; without it,
  write the reference as `'ref/ns'`.
* `Module#attribute_methods` is no longer added. A class that defines an
  `attribute_methods` class method of its own still has it used.
* `Anise::VERSION` is a plain constant. `Anise.metadata` and the
  `anise.yml` file behind it are gone.
* The annotations waiting for the next method are kept by each class,
  with `pending_annotations`, in place of one table shared by all.
* The unit tests run on Spectrum, and now assert what they describe.
* The QED demonstrations run on QED 3, in CI, and have a new one on
  namespaces.

* The annotated `attr` methods return the names of the methods they
  made, as Ruby's own do, so `private attr_accessor(:a, :doc=>"x")`
  makes the writer private as well. They returned the attributes' names.

Documented, not changed: a `private` line on its own does not apply to
annotated attributes. See the README.

Fixes:

* `instance_attributes` and `classified_attributes` were always empty.
* An `attr_` method defined by the class itself, as opposed to one it
  inherited, could not be annotated: it raised NoMethodError.
* `attr_callback` was itself treated as an attribute method.
* A variable annotator annotated every method defined after it, with
  nil, where it should annotate only the next method after the variable
  is set. The variable is now removed once used.
* `Annotative::Variables#annotator` raised NameError.


## 0.7.0 / 2012-03-26

This release has some major API changes. Most significantly a number
of modules have been renamed. The `Method` module has been renamed to
`Annotative::Methods`. Likewise the `Attribute` module has been ranamed
to `Annotative::Attributes`, and so on. These have been renamed so that
including `Anise` in the toplevel will not cause conflicts with any
other modules or classes an application or library might be using.
In addition these modules now must use `extend` rather then `include`
to be mixed into a class or module, since they conatin only class methods.

Changes:

* Rename Annotations module to Annotations::Store.
* Rename Annotation module to Annotations.
* Rename Method module to Annotative::Methods.
* Rename Attribute module to Annotative::Attributes.
* Add #method_annotation for use in custom class method.
* Discourage #method_annotator in favor of #method_annotation.


## 0.6.0 / 2011-05-16

This release fixes an bug in which append_features cant be called b/c
it is a private method. This release also renames `ClassMethods`
modules to `Aid`.

Changes:

* Fixed private method call to #append_features.
* Rename ClassMethods to Aid.


## 0.5.0 / 2011-04-30

The primary changes in this release are behind the scenes implementation
improvements. The most significant of which is the simplification of
the #append_features code. In addition, annotators have been enhanced
to assign a single argument if one, and an array of arguments if there
are more than one. They can also override the callback altogether.

Changes:

* Simplified #append_features code.
* Use ClassMethod submodules.
* Annotators differentiate one vs. multiple arguments.
* Annotators can override method_added callback.


## 0.4.0 / 2009-05-28

This version adds a callback method called #annotation_added
--a striaght-forward callback method patterned after Ruby's 
other built-in callback methods. The callback should be enough
to allow for the creation of "active" annotations.

Changes:

* Added annotation_added callback.


## 0.2.1 / 2008-10-31

Project reorganization release --mostly some file names have changed.

Changes:

* Renamed some lib files.


## 0.2.0 / 2008-10-28

By making Annotations a module, it can not be used in only the clases
it is needed.

Changes:

* Annotations is a module rather than a core extenstion to Module.


## 0.1.1 / 2008-10-17

Ahoy, mate! This is the first release of Anise.

Changes:

* initial release

