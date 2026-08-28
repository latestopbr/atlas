// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attention_lab_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AttentionLabState {

 List<String> get tokens; List<List<double>> get baseQuery; List<List<double>> get baseKey; List<List<double>> get baseValue; Map<int, List<double>> get queryOverrides; Map<int, List<double>> get keyOverrides; double get temperature; int get selectedToken; String get activePresetId;
/// Create a copy of AttentionLabState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttentionLabStateCopyWith<AttentionLabState> get copyWith => _$AttentionLabStateCopyWithImpl<AttentionLabState>(this as AttentionLabState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttentionLabState&&const DeepCollectionEquality().equals(other.tokens, tokens)&&const DeepCollectionEquality().equals(other.baseQuery, baseQuery)&&const DeepCollectionEquality().equals(other.baseKey, baseKey)&&const DeepCollectionEquality().equals(other.baseValue, baseValue)&&const DeepCollectionEquality().equals(other.queryOverrides, queryOverrides)&&const DeepCollectionEquality().equals(other.keyOverrides, keyOverrides)&&(identical(other.temperature, temperature) || other.temperature == temperature)&&(identical(other.selectedToken, selectedToken) || other.selectedToken == selectedToken)&&(identical(other.activePresetId, activePresetId) || other.activePresetId == activePresetId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(tokens),const DeepCollectionEquality().hash(baseQuery),const DeepCollectionEquality().hash(baseKey),const DeepCollectionEquality().hash(baseValue),const DeepCollectionEquality().hash(queryOverrides),const DeepCollectionEquality().hash(keyOverrides),temperature,selectedToken,activePresetId);

@override
String toString() {
  return 'AttentionLabState(tokens: $tokens, baseQuery: $baseQuery, baseKey: $baseKey, baseValue: $baseValue, queryOverrides: $queryOverrides, keyOverrides: $keyOverrides, temperature: $temperature, selectedToken: $selectedToken, activePresetId: $activePresetId)';
}


}

/// @nodoc
abstract mixin class $AttentionLabStateCopyWith<$Res>  {
  factory $AttentionLabStateCopyWith(AttentionLabState value, $Res Function(AttentionLabState) _then) = _$AttentionLabStateCopyWithImpl;
@useResult
$Res call({
 List<String> tokens, List<List<double>> baseQuery, List<List<double>> baseKey, List<List<double>> baseValue, Map<int, List<double>> queryOverrides, Map<int, List<double>> keyOverrides, double temperature, int selectedToken, String activePresetId
});




}
/// @nodoc
class _$AttentionLabStateCopyWithImpl<$Res>
    implements $AttentionLabStateCopyWith<$Res> {
  _$AttentionLabStateCopyWithImpl(this._self, this._then);

  final AttentionLabState _self;
  final $Res Function(AttentionLabState) _then;

/// Create a copy of AttentionLabState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tokens = null,Object? baseQuery = null,Object? baseKey = null,Object? baseValue = null,Object? queryOverrides = null,Object? keyOverrides = null,Object? temperature = null,Object? selectedToken = null,Object? activePresetId = null,}) {
  return _then(_self.copyWith(
tokens: null == tokens ? _self.tokens : tokens // ignore: cast_nullable_to_non_nullable
as List<String>,baseQuery: null == baseQuery ? _self.baseQuery : baseQuery // ignore: cast_nullable_to_non_nullable
as List<List<double>>,baseKey: null == baseKey ? _self.baseKey : baseKey // ignore: cast_nullable_to_non_nullable
as List<List<double>>,baseValue: null == baseValue ? _self.baseValue : baseValue // ignore: cast_nullable_to_non_nullable
as List<List<double>>,queryOverrides: null == queryOverrides ? _self.queryOverrides : queryOverrides // ignore: cast_nullable_to_non_nullable
as Map<int, List<double>>,keyOverrides: null == keyOverrides ? _self.keyOverrides : keyOverrides // ignore: cast_nullable_to_non_nullable
as Map<int, List<double>>,temperature: null == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double,selectedToken: null == selectedToken ? _self.selectedToken : selectedToken // ignore: cast_nullable_to_non_nullable
as int,activePresetId: null == activePresetId ? _self.activePresetId : activePresetId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AttentionLabState].
extension AttentionLabStatePatterns on AttentionLabState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttentionLabState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttentionLabState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttentionLabState value)  $default,){
final _that = this;
switch (_that) {
case _AttentionLabState():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttentionLabState value)?  $default,){
final _that = this;
switch (_that) {
case _AttentionLabState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> tokens,  List<List<double>> baseQuery,  List<List<double>> baseKey,  List<List<double>> baseValue,  Map<int, List<double>> queryOverrides,  Map<int, List<double>> keyOverrides,  double temperature,  int selectedToken,  String activePresetId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttentionLabState() when $default != null:
return $default(_that.tokens,_that.baseQuery,_that.baseKey,_that.baseValue,_that.queryOverrides,_that.keyOverrides,_that.temperature,_that.selectedToken,_that.activePresetId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> tokens,  List<List<double>> baseQuery,  List<List<double>> baseKey,  List<List<double>> baseValue,  Map<int, List<double>> queryOverrides,  Map<int, List<double>> keyOverrides,  double temperature,  int selectedToken,  String activePresetId)  $default,) {final _that = this;
switch (_that) {
case _AttentionLabState():
return $default(_that.tokens,_that.baseQuery,_that.baseKey,_that.baseValue,_that.queryOverrides,_that.keyOverrides,_that.temperature,_that.selectedToken,_that.activePresetId);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> tokens,  List<List<double>> baseQuery,  List<List<double>> baseKey,  List<List<double>> baseValue,  Map<int, List<double>> queryOverrides,  Map<int, List<double>> keyOverrides,  double temperature,  int selectedToken,  String activePresetId)?  $default,) {final _that = this;
switch (_that) {
case _AttentionLabState() when $default != null:
return $default(_that.tokens,_that.baseQuery,_that.baseKey,_that.baseValue,_that.queryOverrides,_that.keyOverrides,_that.temperature,_that.selectedToken,_that.activePresetId);case _:
  return null;

}
}

}

/// @nodoc


class _AttentionLabState extends AttentionLabState {
  const _AttentionLabState({required final  List<String> tokens, required final  List<List<double>> baseQuery, required final  List<List<double>> baseKey, required final  List<List<double>> baseValue, required final  Map<int, List<double>> queryOverrides, required final  Map<int, List<double>> keyOverrides, required this.temperature, required this.selectedToken, required this.activePresetId}): _tokens = tokens,_baseQuery = baseQuery,_baseKey = baseKey,_baseValue = baseValue,_queryOverrides = queryOverrides,_keyOverrides = keyOverrides,super._();
  

 final  List<String> _tokens;
@override List<String> get tokens {
  if (_tokens is EqualUnmodifiableListView) return _tokens;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tokens);
}

 final  List<List<double>> _baseQuery;
@override List<List<double>> get baseQuery {
  if (_baseQuery is EqualUnmodifiableListView) return _baseQuery;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_baseQuery);
}

 final  List<List<double>> _baseKey;
@override List<List<double>> get baseKey {
  if (_baseKey is EqualUnmodifiableListView) return _baseKey;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_baseKey);
}

 final  List<List<double>> _baseValue;
@override List<List<double>> get baseValue {
  if (_baseValue is EqualUnmodifiableListView) return _baseValue;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_baseValue);
}

 final  Map<int, List<double>> _queryOverrides;
@override Map<int, List<double>> get queryOverrides {
  if (_queryOverrides is EqualUnmodifiableMapView) return _queryOverrides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_queryOverrides);
}

 final  Map<int, List<double>> _keyOverrides;
@override Map<int, List<double>> get keyOverrides {
  if (_keyOverrides is EqualUnmodifiableMapView) return _keyOverrides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_keyOverrides);
}

@override final  double temperature;
@override final  int selectedToken;
@override final  String activePresetId;

/// Create a copy of AttentionLabState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttentionLabStateCopyWith<_AttentionLabState> get copyWith => __$AttentionLabStateCopyWithImpl<_AttentionLabState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttentionLabState&&const DeepCollectionEquality().equals(other._tokens, _tokens)&&const DeepCollectionEquality().equals(other._baseQuery, _baseQuery)&&const DeepCollectionEquality().equals(other._baseKey, _baseKey)&&const DeepCollectionEquality().equals(other._baseValue, _baseValue)&&const DeepCollectionEquality().equals(other._queryOverrides, _queryOverrides)&&const DeepCollectionEquality().equals(other._keyOverrides, _keyOverrides)&&(identical(other.temperature, temperature) || other.temperature == temperature)&&(identical(other.selectedToken, selectedToken) || other.selectedToken == selectedToken)&&(identical(other.activePresetId, activePresetId) || other.activePresetId == activePresetId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_tokens),const DeepCollectionEquality().hash(_baseQuery),const DeepCollectionEquality().hash(_baseKey),const DeepCollectionEquality().hash(_baseValue),const DeepCollectionEquality().hash(_queryOverrides),const DeepCollectionEquality().hash(_keyOverrides),temperature,selectedToken,activePresetId);

@override
String toString() {
  return 'AttentionLabState(tokens: $tokens, baseQuery: $baseQuery, baseKey: $baseKey, baseValue: $baseValue, queryOverrides: $queryOverrides, keyOverrides: $keyOverrides, temperature: $temperature, selectedToken: $selectedToken, activePresetId: $activePresetId)';
}


}

/// @nodoc
abstract mixin class _$AttentionLabStateCopyWith<$Res> implements $AttentionLabStateCopyWith<$Res> {
  factory _$AttentionLabStateCopyWith(_AttentionLabState value, $Res Function(_AttentionLabState) _then) = __$AttentionLabStateCopyWithImpl;
@override @useResult
$Res call({
 List<String> tokens, List<List<double>> baseQuery, List<List<double>> baseKey, List<List<double>> baseValue, Map<int, List<double>> queryOverrides, Map<int, List<double>> keyOverrides, double temperature, int selectedToken, String activePresetId
});




}
/// @nodoc
class __$AttentionLabStateCopyWithImpl<$Res>
    implements _$AttentionLabStateCopyWith<$Res> {
  __$AttentionLabStateCopyWithImpl(this._self, this._then);

  final _AttentionLabState _self;
  final $Res Function(_AttentionLabState) _then;

/// Create a copy of AttentionLabState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tokens = null,Object? baseQuery = null,Object? baseKey = null,Object? baseValue = null,Object? queryOverrides = null,Object? keyOverrides = null,Object? temperature = null,Object? selectedToken = null,Object? activePresetId = null,}) {
  return _then(_AttentionLabState(
tokens: null == tokens ? _self._tokens : tokens // ignore: cast_nullable_to_non_nullable
as List<String>,baseQuery: null == baseQuery ? _self._baseQuery : baseQuery // ignore: cast_nullable_to_non_nullable
as List<List<double>>,baseKey: null == baseKey ? _self._baseKey : baseKey // ignore: cast_nullable_to_non_nullable
as List<List<double>>,baseValue: null == baseValue ? _self._baseValue : baseValue // ignore: cast_nullable_to_non_nullable
as List<List<double>>,queryOverrides: null == queryOverrides ? _self._queryOverrides : queryOverrides // ignore: cast_nullable_to_non_nullable
as Map<int, List<double>>,keyOverrides: null == keyOverrides ? _self._keyOverrides : keyOverrides // ignore: cast_nullable_to_non_nullable
as Map<int, List<double>>,temperature: null == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double,selectedToken: null == selectedToken ? _self.selectedToken : selectedToken // ignore: cast_nullable_to_non_nullable
as int,activePresetId: null == activePresetId ? _self.activePresetId : activePresetId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
