// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CropInfo {

 String get crop; String get labelEn; String get labelUr; String? get season; bool get hasYieldModel; bool get perishable;
/// Create a copy of CropInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CropInfoCopyWith<CropInfo> get copyWith => _$CropInfoCopyWithImpl<CropInfo>(this as CropInfo, _$identity);

  /// Serializes this CropInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CropInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CropInfo&&(identical(other.crop, _this.crop) || other.crop == _this.crop)&&(identical(other.labelEn, _this.labelEn) || other.labelEn == _this.labelEn)&&(identical(other.labelUr, _this.labelUr) || other.labelUr == _this.labelUr)&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.hasYieldModel, _this.hasYieldModel) || other.hasYieldModel == _this.hasYieldModel)&&(identical(other.perishable, _this.perishable) || other.perishable == _this.perishable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CropInfo;
  return Object.hash(runtimeType,_this.crop,_this.labelEn,_this.labelUr,_this.season,_this.hasYieldModel,_this.perishable);
}

@override
String toString() {
  final _this = this as CropInfo;
  return 'CropInfo(crop: ${_this.crop}, labelEn: ${_this.labelEn}, labelUr: ${_this.labelUr}, season: ${_this.season}, hasYieldModel: ${_this.hasYieldModel}, perishable: ${_this.perishable})';
}


}

/// @nodoc
abstract mixin class $CropInfoCopyWith<$Res>  {
  factory $CropInfoCopyWith(CropInfo value, $Res Function(CropInfo) _then) = _$CropInfoCopyWithImpl;
@useResult
$Res call({
 String crop, String labelEn, String labelUr, String? season, bool hasYieldModel, bool perishable
});




}
/// @nodoc
class _$CropInfoCopyWithImpl<$Res>
    implements $CropInfoCopyWith<$Res> {
  _$CropInfoCopyWithImpl(this._self, this._then);

  final CropInfo _self;
  final $Res Function(CropInfo) _then;

/// Create a copy of CropInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crop = null,Object? labelEn = null,Object? labelUr = null,Object? season = freezed,Object? hasYieldModel = null,Object? perishable = null,}) {
  return _then(CropInfo(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,labelEn: null == labelEn ? _self.labelEn : labelEn // ignore: cast_nullable_to_non_nullable
as String,labelUr: null == labelUr ? _self.labelUr : labelUr // ignore: cast_nullable_to_non_nullable
as String,season: freezed == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String?,hasYieldModel: null == hasYieldModel ? _self.hasYieldModel : hasYieldModel // ignore: cast_nullable_to_non_nullable
as bool,perishable: null == perishable ? _self.perishable : perishable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CropInfo].
extension CropInfoPatterns on CropInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CropInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CropInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CropInfo value)  $default,){
final _that = this;
switch (_that) {
case _CropInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CropInfo value)?  $default,){
final _that = this;
switch (_that) {
case _CropInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String crop,  String labelEn,  String labelUr,  String? season,  bool hasYieldModel,  bool perishable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CropInfo() when $default != null:
return $default(_that.crop,_that.labelEn,_that.labelUr,_that.season,_that.hasYieldModel,_that.perishable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String crop,  String labelEn,  String labelUr,  String? season,  bool hasYieldModel,  bool perishable)  $default,) {final _that = this;
switch (_that) {
case _CropInfo():
return $default(_that.crop,_that.labelEn,_that.labelUr,_that.season,_that.hasYieldModel,_that.perishable);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String crop,  String labelEn,  String labelUr,  String? season,  bool hasYieldModel,  bool perishable)?  $default,) {final _that = this;
switch (_that) {
case _CropInfo() when $default != null:
return $default(_that.crop,_that.labelEn,_that.labelUr,_that.season,_that.hasYieldModel,_that.perishable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CropInfo implements CropInfo {
  const _CropInfo({required this.crop, required this.labelEn, required this.labelUr, this.season, required this.hasYieldModel, required this.perishable});
  factory _CropInfo.fromJson(Map<String, dynamic> json) => _$CropInfoFromJson(json);

@override final  String crop;
@override final  String labelEn;
@override final  String labelUr;
@override final  String? season;
@override final  bool hasYieldModel;
@override final  bool perishable;

/// Create a copy of CropInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CropInfoCopyWith<_CropInfo> get copyWith => __$CropInfoCopyWithImpl<_CropInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CropInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CropInfo&&(identical(other.crop, crop) || other.crop == crop)&&(identical(other.labelEn, labelEn) || other.labelEn == labelEn)&&(identical(other.labelUr, labelUr) || other.labelUr == labelUr)&&(identical(other.season, season) || other.season == season)&&(identical(other.hasYieldModel, hasYieldModel) || other.hasYieldModel == hasYieldModel)&&(identical(other.perishable, perishable) || other.perishable == perishable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,crop,labelEn,labelUr,season,hasYieldModel,perishable);
}

@override
String toString() {
    return 'CropInfo(crop: $crop, labelEn: $labelEn, labelUr: $labelUr, season: $season, hasYieldModel: $hasYieldModel, perishable: $perishable)';
}


}

/// @nodoc
abstract mixin class _$CropInfoCopyWith<$Res> implements $CropInfoCopyWith<$Res> {
  factory _$CropInfoCopyWith(_CropInfo value, $Res Function(_CropInfo) _then) = __$CropInfoCopyWithImpl;
@override @useResult
$Res call({
 String crop, String labelEn, String labelUr, String? season, bool hasYieldModel, bool perishable
});




}
/// @nodoc
class __$CropInfoCopyWithImpl<$Res>
    implements _$CropInfoCopyWith<$Res> {
  __$CropInfoCopyWithImpl(this._self, this._then);

  final _CropInfo _self;
  final $Res Function(_CropInfo) _then;

/// Create a copy of CropInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crop = null,Object? labelEn = null,Object? labelUr = null,Object? season = freezed,Object? hasYieldModel = null,Object? perishable = null,}) {
  return _then(_CropInfo(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,labelEn: null == labelEn ? _self.labelEn : labelEn // ignore: cast_nullable_to_non_nullable
as String,labelUr: null == labelUr ? _self.labelUr : labelUr // ignore: cast_nullable_to_non_nullable
as String,season: freezed == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String?,hasYieldModel: null == hasYieldModel ? _self.hasYieldModel : hasYieldModel // ignore: cast_nullable_to_non_nullable
as bool,perishable: null == perishable ? _self.perishable : perishable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MandiInfo {

 String get name; String get district; double get lat; double get lon; List<String> get cropsAccepted; bool get coordsApproximate; bool get isSynthetic;
/// Create a copy of MandiInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MandiInfoCopyWith<MandiInfo> get copyWith => _$MandiInfoCopyWithImpl<MandiInfo>(this as MandiInfo, _$identity);

  /// Serializes this MandiInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MandiInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MandiInfo&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&const DeepCollectionEquality().equals(other.cropsAccepted, _this.cropsAccepted)&&(identical(other.coordsApproximate, _this.coordsApproximate) || other.coordsApproximate == _this.coordsApproximate)&&(identical(other.isSynthetic, _this.isSynthetic) || other.isSynthetic == _this.isSynthetic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MandiInfo;
  return Object.hash(runtimeType,_this.name,_this.district,_this.lat,_this.lon,const DeepCollectionEquality().hash(_this.cropsAccepted),_this.coordsApproximate,_this.isSynthetic);
}

@override
String toString() {
  final _this = this as MandiInfo;
  return 'MandiInfo(name: ${_this.name}, district: ${_this.district}, lat: ${_this.lat}, lon: ${_this.lon}, cropsAccepted: ${_this.cropsAccepted}, coordsApproximate: ${_this.coordsApproximate}, isSynthetic: ${_this.isSynthetic})';
}


}

/// @nodoc
abstract mixin class $MandiInfoCopyWith<$Res>  {
  factory $MandiInfoCopyWith(MandiInfo value, $Res Function(MandiInfo) _then) = _$MandiInfoCopyWithImpl;
@useResult
$Res call({
 String name, String district, double lat, double lon, List<String> cropsAccepted, bool coordsApproximate, bool isSynthetic
});




}
/// @nodoc
class _$MandiInfoCopyWithImpl<$Res>
    implements $MandiInfoCopyWith<$Res> {
  _$MandiInfoCopyWithImpl(this._self, this._then);

  final MandiInfo _self;
  final $Res Function(MandiInfo) _then;

/// Create a copy of MandiInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? district = null,Object? lat = null,Object? lon = null,Object? cropsAccepted = null,Object? coordsApproximate = null,Object? isSynthetic = null,}) {
  return _then(MandiInfo(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,cropsAccepted: null == cropsAccepted ? _self.cropsAccepted : cropsAccepted // ignore: cast_nullable_to_non_nullable
as List<String>,coordsApproximate: null == coordsApproximate ? _self.coordsApproximate : coordsApproximate // ignore: cast_nullable_to_non_nullable
as bool,isSynthetic: null == isSynthetic ? _self.isSynthetic : isSynthetic // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MandiInfo].
extension MandiInfoPatterns on MandiInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MandiInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MandiInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MandiInfo value)  $default,){
final _that = this;
switch (_that) {
case _MandiInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MandiInfo value)?  $default,){
final _that = this;
switch (_that) {
case _MandiInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String district,  double lat,  double lon,  List<String> cropsAccepted,  bool coordsApproximate,  bool isSynthetic)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MandiInfo() when $default != null:
return $default(_that.name,_that.district,_that.lat,_that.lon,_that.cropsAccepted,_that.coordsApproximate,_that.isSynthetic);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String district,  double lat,  double lon,  List<String> cropsAccepted,  bool coordsApproximate,  bool isSynthetic)  $default,) {final _that = this;
switch (_that) {
case _MandiInfo():
return $default(_that.name,_that.district,_that.lat,_that.lon,_that.cropsAccepted,_that.coordsApproximate,_that.isSynthetic);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String district,  double lat,  double lon,  List<String> cropsAccepted,  bool coordsApproximate,  bool isSynthetic)?  $default,) {final _that = this;
switch (_that) {
case _MandiInfo() when $default != null:
return $default(_that.name,_that.district,_that.lat,_that.lon,_that.cropsAccepted,_that.coordsApproximate,_that.isSynthetic);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MandiInfo implements MandiInfo {
  const _MandiInfo({required this.name, required this.district, required this.lat, required this.lon, required  List<String> cropsAccepted, required this.coordsApproximate, required this.isSynthetic}): _cropsAccepted = cropsAccepted;
  factory _MandiInfo.fromJson(Map<String, dynamic> json) => _$MandiInfoFromJson(json);

@override final  String name;
@override final  String district;
@override final  double lat;
@override final  double lon;
 final  List<String> _cropsAccepted;
@override List<String> get cropsAccepted {
  if (_cropsAccepted is EqualUnmodifiableListView) return _cropsAccepted;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cropsAccepted);
}

@override final  bool coordsApproximate;
@override final  bool isSynthetic;

/// Create a copy of MandiInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MandiInfoCopyWith<_MandiInfo> get copyWith => __$MandiInfoCopyWithImpl<_MandiInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MandiInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MandiInfo&&(identical(other.name, name) || other.name == name)&&(identical(other.district, district) || other.district == district)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&const DeepCollectionEquality().equals(other.cropsAccepted, _cropsAccepted)&&(identical(other.coordsApproximate, coordsApproximate) || other.coordsApproximate == coordsApproximate)&&(identical(other.isSynthetic, isSynthetic) || other.isSynthetic == isSynthetic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,district,lat,lon,const DeepCollectionEquality().hash(_cropsAccepted),coordsApproximate,isSynthetic);
}

@override
String toString() {
    return 'MandiInfo(name: $name, district: $district, lat: $lat, lon: $lon, cropsAccepted: $cropsAccepted, coordsApproximate: $coordsApproximate, isSynthetic: $isSynthetic)';
}


}

/// @nodoc
abstract mixin class _$MandiInfoCopyWith<$Res> implements $MandiInfoCopyWith<$Res> {
  factory _$MandiInfoCopyWith(_MandiInfo value, $Res Function(_MandiInfo) _then) = __$MandiInfoCopyWithImpl;
@override @useResult
$Res call({
 String name, String district, double lat, double lon, List<String> cropsAccepted, bool coordsApproximate, bool isSynthetic
});




}
/// @nodoc
class __$MandiInfoCopyWithImpl<$Res>
    implements _$MandiInfoCopyWith<$Res> {
  __$MandiInfoCopyWithImpl(this._self, this._then);

  final _MandiInfo _self;
  final $Res Function(_MandiInfo) _then;

/// Create a copy of MandiInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? district = null,Object? lat = null,Object? lon = null,Object? cropsAccepted = null,Object? coordsApproximate = null,Object? isSynthetic = null,}) {
  return _then(_MandiInfo(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,cropsAccepted: null == cropsAccepted ? _self._cropsAccepted : cropsAccepted // ignore: cast_nullable_to_non_nullable
as List<String>,coordsApproximate: null == coordsApproximate ? _self.coordsApproximate : coordsApproximate // ignore: cast_nullable_to_non_nullable
as bool,isSynthetic: null == isSynthetic ? _self.isSynthetic : isSynthetic // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Health {

 String get status; String get apiVersion; List<String> get missing; Map<String, bool> get synthetic;
/// Create a copy of Health
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthCopyWith<Health> get copyWith => _$HealthCopyWithImpl<Health>(this as Health, _$identity);

  /// Serializes this Health to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Health;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Health&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.apiVersion, _this.apiVersion) || other.apiVersion == _this.apiVersion)&&const DeepCollectionEquality().equals(other.missing, _this.missing)&&const DeepCollectionEquality().equals(other.synthetic, _this.synthetic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Health;
  return Object.hash(runtimeType,_this.status,_this.apiVersion,const DeepCollectionEquality().hash(_this.missing),const DeepCollectionEquality().hash(_this.synthetic));
}

@override
String toString() {
  final _this = this as Health;
  return 'Health(status: ${_this.status}, apiVersion: ${_this.apiVersion}, missing: ${_this.missing}, synthetic: ${_this.synthetic})';
}


}

/// @nodoc
abstract mixin class $HealthCopyWith<$Res>  {
  factory $HealthCopyWith(Health value, $Res Function(Health) _then) = _$HealthCopyWithImpl;
@useResult
$Res call({
 String status, String apiVersion, List<String> missing, Map<String, bool> synthetic
});




}
/// @nodoc
class _$HealthCopyWithImpl<$Res>
    implements $HealthCopyWith<$Res> {
  _$HealthCopyWithImpl(this._self, this._then);

  final Health _self;
  final $Res Function(Health) _then;

/// Create a copy of Health
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? apiVersion = null,Object? missing = null,Object? synthetic = null,}) {
  return _then(Health(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,apiVersion: null == apiVersion ? _self.apiVersion : apiVersion // ignore: cast_nullable_to_non_nullable
as String,missing: null == missing ? _self.missing : missing // ignore: cast_nullable_to_non_nullable
as List<String>,synthetic: null == synthetic ? _self.synthetic : synthetic // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}

}


/// Adds pattern-matching-related methods to [Health].
extension HealthPatterns on Health {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Health value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Health() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Health value)  $default,){
final _that = this;
switch (_that) {
case _Health():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Health value)?  $default,){
final _that = this;
switch (_that) {
case _Health() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String apiVersion,  List<String> missing,  Map<String, bool> synthetic)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Health() when $default != null:
return $default(_that.status,_that.apiVersion,_that.missing,_that.synthetic);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String apiVersion,  List<String> missing,  Map<String, bool> synthetic)  $default,) {final _that = this;
switch (_that) {
case _Health():
return $default(_that.status,_that.apiVersion,_that.missing,_that.synthetic);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String apiVersion,  List<String> missing,  Map<String, bool> synthetic)?  $default,) {final _that = this;
switch (_that) {
case _Health() when $default != null:
return $default(_that.status,_that.apiVersion,_that.missing,_that.synthetic);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Health implements Health {
  const _Health({required this.status, required this.apiVersion,  List<String> missing = const <String>[],  Map<String, bool> synthetic = const <String, bool>{}}): _missing = missing,_synthetic = synthetic;
  factory _Health.fromJson(Map<String, dynamic> json) => _$HealthFromJson(json);

@override final  String status;
@override final  String apiVersion;
 final  List<String> _missing;
@override@JsonKey() List<String> get missing {
  if (_missing is EqualUnmodifiableListView) return _missing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missing);
}

 final  Map<String, bool> _synthetic;
@override@JsonKey() Map<String, bool> get synthetic {
  if (_synthetic is EqualUnmodifiableMapView) return _synthetic;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_synthetic);
}


/// Create a copy of Health
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthCopyWith<_Health> get copyWith => __$HealthCopyWithImpl<_Health>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HealthToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Health&&(identical(other.status, status) || other.status == status)&&(identical(other.apiVersion, apiVersion) || other.apiVersion == apiVersion)&&const DeepCollectionEquality().equals(other.missing, _missing)&&const DeepCollectionEquality().equals(other.synthetic, _synthetic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,apiVersion,const DeepCollectionEquality().hash(_missing),const DeepCollectionEquality().hash(_synthetic));
}

@override
String toString() {
    return 'Health(status: $status, apiVersion: $apiVersion, missing: $missing, synthetic: $synthetic)';
}


}

/// @nodoc
abstract mixin class _$HealthCopyWith<$Res> implements $HealthCopyWith<$Res> {
  factory _$HealthCopyWith(_Health value, $Res Function(_Health) _then) = __$HealthCopyWithImpl;
@override @useResult
$Res call({
 String status, String apiVersion, List<String> missing, Map<String, bool> synthetic
});




}
/// @nodoc
class __$HealthCopyWithImpl<$Res>
    implements _$HealthCopyWith<$Res> {
  __$HealthCopyWithImpl(this._self, this._then);

  final _Health _self;
  final $Res Function(_Health) _then;

/// Create a copy of Health
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? apiVersion = null,Object? missing = null,Object? synthetic = null,}) {
  return _then(_Health(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,apiVersion: null == apiVersion ? _self.apiVersion : apiVersion // ignore: cast_nullable_to_non_nullable
as String,missing: null == missing ? _self._missing : missing // ignore: cast_nullable_to_non_nullable
as List<String>,synthetic: null == synthetic ? _self._synthetic : synthetic // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}


}


/// @nodoc
mixin _$User {

 int get id; String get username; String get displayName;
/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserCopyWith<User> get copyWith => _$UserCopyWithImpl<User>(this as User, _$identity);

  /// Serializes this User to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as User;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is User&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as User;
  return Object.hash(runtimeType,_this.id,_this.username,_this.displayName);
}

@override
String toString() {
  final _this = this as User;
  return 'User(id: ${_this.id}, username: ${_this.username}, displayName: ${_this.displayName})';
}


}

/// @nodoc
abstract mixin class $UserCopyWith<$Res>  {
  factory $UserCopyWith(User value, $Res Function(User) _then) = _$UserCopyWithImpl;
@useResult
$Res call({
 int id, String username, String displayName
});




}
/// @nodoc
class _$UserCopyWithImpl<$Res>
    implements $UserCopyWith<$Res> {
  _$UserCopyWithImpl(this._self, this._then);

  final User _self;
  final $Res Function(User) _then;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? username = null,Object? displayName = null,}) {
  return _then(User(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [User].
extension UserPatterns on User {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _User value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _User() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _User value)  $default,){
final _that = this;
switch (_that) {
case _User():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _User value)?  $default,){
final _that = this;
switch (_that) {
case _User() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String username,  String displayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _User() when $default != null:
return $default(_that.id,_that.username,_that.displayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String username,  String displayName)  $default,) {final _that = this;
switch (_that) {
case _User():
return $default(_that.id,_that.username,_that.displayName);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String username,  String displayName)?  $default,) {final _that = this;
switch (_that) {
case _User() when $default != null:
return $default(_that.id,_that.username,_that.displayName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _User implements User {
  const _User({required this.id, required this.username, this.displayName = ''});
  factory _User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

@override final  int id;
@override final  String username;
@override@JsonKey() final  String displayName;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserCopyWith<_User> get copyWith => __$UserCopyWithImpl<_User>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _User&&(identical(other.id, id) || other.id == id)&&(identical(other.username, username) || other.username == username)&&(identical(other.displayName, displayName) || other.displayName == displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,username,displayName);
}

@override
String toString() {
    return 'User(id: $id, username: $username, displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$UserCopyWith<$Res> implements $UserCopyWith<$Res> {
  factory _$UserCopyWith(_User value, $Res Function(_User) _then) = __$UserCopyWithImpl;
@override @useResult
$Res call({
 int id, String username, String displayName
});




}
/// @nodoc
class __$UserCopyWithImpl<$Res>
    implements _$UserCopyWith<$Res> {
  __$UserCopyWithImpl(this._self, this._then);

  final _User _self;
  final $Res Function(_User) _then;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? username = null,Object? displayName = null,}) {
  return _then(_User(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AuthSession {

 String get accessToken; User get user;
/// Create a copy of AuthSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthSessionCopyWith<AuthSession> get copyWith => _$AuthSessionCopyWithImpl<AuthSession>(this as AuthSession, _$identity);

  /// Serializes this AuthSession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSession&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.user, _this.user) || other.user == _this.user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthSession;
  return Object.hash(runtimeType,_this.accessToken,_this.user);
}

@override
String toString() {
  final _this = this as AuthSession;
  return 'AuthSession(accessToken: ${_this.accessToken}, user: ${_this.user})';
}


}

/// @nodoc
abstract mixin class $AuthSessionCopyWith<$Res>  {
  factory $AuthSessionCopyWith(AuthSession value, $Res Function(AuthSession) _then) = _$AuthSessionCopyWithImpl;
@useResult
$Res call({
 String accessToken, User user
});


$UserCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthSessionCopyWithImpl<$Res>
    implements $AuthSessionCopyWith<$Res> {
  _$AuthSessionCopyWithImpl(this._self, this._then);

  final AuthSession _self;
  final $Res Function(AuthSession) _then;

/// Create a copy of AuthSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = null,Object? user = null,}) {
  return _then(AuthSession(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,
  ));
}
/// Create a copy of AuthSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthSession].
extension AuthSessionPatterns on AuthSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthSession value)  $default,){
final _that = this;
switch (_that) {
case _AuthSession():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthSession value)?  $default,){
final _that = this;
switch (_that) {
case _AuthSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accessToken,  User user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthSession() when $default != null:
return $default(_that.accessToken,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accessToken,  User user)  $default,) {final _that = this;
switch (_that) {
case _AuthSession():
return $default(_that.accessToken,_that.user);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accessToken,  User user)?  $default,) {final _that = this;
switch (_that) {
case _AuthSession() when $default != null:
return $default(_that.accessToken,_that.user);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthSession implements AuthSession {
  const _AuthSession({required this.accessToken, required this.user});
  factory _AuthSession.fromJson(Map<String, dynamic> json) => _$AuthSessionFromJson(json);

@override final  String accessToken;
@override final  User user;

/// Create a copy of AuthSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthSessionCopyWith<_AuthSession> get copyWith => __$AuthSessionCopyWithImpl<_AuthSession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthSessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthSession&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.user, user) || other.user == user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accessToken,user);
}

@override
String toString() {
    return 'AuthSession(accessToken: $accessToken, user: $user)';
}


}

/// @nodoc
abstract mixin class _$AuthSessionCopyWith<$Res> implements $AuthSessionCopyWith<$Res> {
  factory _$AuthSessionCopyWith(_AuthSession value, $Res Function(_AuthSession) _then) = __$AuthSessionCopyWithImpl;
@override @useResult
$Res call({
 String accessToken, User user
});


@override $UserCopyWith<$Res> get user;

}
/// @nodoc
class __$AuthSessionCopyWithImpl<$Res>
    implements _$AuthSessionCopyWith<$Res> {
  __$AuthSessionCopyWithImpl(this._self, this._then);

  final _AuthSession _self;
  final $Res Function(_AuthSession) _then;

/// Create a copy of AuthSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = null,Object? user = null,}) {
  return _then(_AuthSession(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User,
  ));
}

/// Create a copy of AuthSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res> get user {
  
  return $UserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// @nodoc
mixin _$Farm {

 int get id; String get name; double get lat; double get lon; double get acreage; String get nearestDistrict;
/// Create a copy of Farm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FarmCopyWith<Farm> get copyWith => _$FarmCopyWithImpl<Farm>(this as Farm, _$identity);

  /// Serializes this Farm to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Farm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Farm&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&(identical(other.acreage, _this.acreage) || other.acreage == _this.acreage)&&(identical(other.nearestDistrict, _this.nearestDistrict) || other.nearestDistrict == _this.nearestDistrict));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Farm;
  return Object.hash(runtimeType,_this.id,_this.name,_this.lat,_this.lon,_this.acreage,_this.nearestDistrict);
}

@override
String toString() {
  final _this = this as Farm;
  return 'Farm(id: ${_this.id}, name: ${_this.name}, lat: ${_this.lat}, lon: ${_this.lon}, acreage: ${_this.acreage}, nearestDistrict: ${_this.nearestDistrict})';
}


}

/// @nodoc
abstract mixin class $FarmCopyWith<$Res>  {
  factory $FarmCopyWith(Farm value, $Res Function(Farm) _then) = _$FarmCopyWithImpl;
@useResult
$Res call({
 int id, String name, double lat, double lon, double acreage, String nearestDistrict
});




}
/// @nodoc
class _$FarmCopyWithImpl<$Res>
    implements $FarmCopyWith<$Res> {
  _$FarmCopyWithImpl(this._self, this._then);

  final Farm _self;
  final $Res Function(Farm) _then;

/// Create a copy of Farm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? lat = null,Object? lon = null,Object? acreage = null,Object? nearestDistrict = null,}) {
  return _then(Farm(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,acreage: null == acreage ? _self.acreage : acreage // ignore: cast_nullable_to_non_nullable
as double,nearestDistrict: null == nearestDistrict ? _self.nearestDistrict : nearestDistrict // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Farm].
extension FarmPatterns on Farm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Farm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Farm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Farm value)  $default,){
final _that = this;
switch (_that) {
case _Farm():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Farm value)?  $default,){
final _that = this;
switch (_that) {
case _Farm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  double lat,  double lon,  double acreage,  String nearestDistrict)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Farm() when $default != null:
return $default(_that.id,_that.name,_that.lat,_that.lon,_that.acreage,_that.nearestDistrict);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  double lat,  double lon,  double acreage,  String nearestDistrict)  $default,) {final _that = this;
switch (_that) {
case _Farm():
return $default(_that.id,_that.name,_that.lat,_that.lon,_that.acreage,_that.nearestDistrict);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  double lat,  double lon,  double acreage,  String nearestDistrict)?  $default,) {final _that = this;
switch (_that) {
case _Farm() when $default != null:
return $default(_that.id,_that.name,_that.lat,_that.lon,_that.acreage,_that.nearestDistrict);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Farm implements Farm {
  const _Farm({required this.id, required this.name, required this.lat, required this.lon, required this.acreage, required this.nearestDistrict});
  factory _Farm.fromJson(Map<String, dynamic> json) => _$FarmFromJson(json);

@override final  int id;
@override final  String name;
@override final  double lat;
@override final  double lon;
@override final  double acreage;
@override final  String nearestDistrict;

/// Create a copy of Farm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FarmCopyWith<_Farm> get copyWith => __$FarmCopyWithImpl<_Farm>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FarmToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Farm&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&(identical(other.acreage, acreage) || other.acreage == acreage)&&(identical(other.nearestDistrict, nearestDistrict) || other.nearestDistrict == nearestDistrict));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,lat,lon,acreage,nearestDistrict);
}

@override
String toString() {
    return 'Farm(id: $id, name: $name, lat: $lat, lon: $lon, acreage: $acreage, nearestDistrict: $nearestDistrict)';
}


}

/// @nodoc
abstract mixin class _$FarmCopyWith<$Res> implements $FarmCopyWith<$Res> {
  factory _$FarmCopyWith(_Farm value, $Res Function(_Farm) _then) = __$FarmCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, double lat, double lon, double acreage, String nearestDistrict
});




}
/// @nodoc
class __$FarmCopyWithImpl<$Res>
    implements _$FarmCopyWith<$Res> {
  __$FarmCopyWithImpl(this._self, this._then);

  final _Farm _self;
  final $Res Function(_Farm) _then;

/// Create a copy of Farm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? lat = null,Object? lon = null,Object? acreage = null,Object? nearestDistrict = null,}) {
  return _then(_Farm(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,acreage: null == acreage ? _self.acreage : acreage // ignore: cast_nullable_to_non_nullable
as double,nearestDistrict: null == nearestDistrict ? _self.nearestDistrict : nearestDistrict // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SoilValue {

 double get value; double get std; String get unit; String get category; String get interpretation;
/// Create a copy of SoilValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoilValueCopyWith<SoilValue> get copyWith => _$SoilValueCopyWithImpl<SoilValue>(this as SoilValue, _$identity);

  /// Serializes this SoilValue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SoilValue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SoilValue&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.std, _this.std) || other.std == _this.std)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.interpretation, _this.interpretation) || other.interpretation == _this.interpretation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SoilValue;
  return Object.hash(runtimeType,_this.value,_this.std,_this.unit,_this.category,_this.interpretation);
}

@override
String toString() {
  final _this = this as SoilValue;
  return 'SoilValue(value: ${_this.value}, std: ${_this.std}, unit: ${_this.unit}, category: ${_this.category}, interpretation: ${_this.interpretation})';
}


}

/// @nodoc
abstract mixin class $SoilValueCopyWith<$Res>  {
  factory $SoilValueCopyWith(SoilValue value, $Res Function(SoilValue) _then) = _$SoilValueCopyWithImpl;
@useResult
$Res call({
 double value, double std, String unit, String category, String interpretation
});




}
/// @nodoc
class _$SoilValueCopyWithImpl<$Res>
    implements $SoilValueCopyWith<$Res> {
  _$SoilValueCopyWithImpl(this._self, this._then);

  final SoilValue _self;
  final $Res Function(SoilValue) _then;

/// Create a copy of SoilValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? std = null,Object? unit = null,Object? category = null,Object? interpretation = null,}) {
  return _then(SoilValue(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,std: null == std ? _self.std : std // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,interpretation: null == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SoilValue].
extension SoilValuePatterns on SoilValue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SoilValue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SoilValue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SoilValue value)  $default,){
final _that = this;
switch (_that) {
case _SoilValue():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SoilValue value)?  $default,){
final _that = this;
switch (_that) {
case _SoilValue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double value,  double std,  String unit,  String category,  String interpretation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SoilValue() when $default != null:
return $default(_that.value,_that.std,_that.unit,_that.category,_that.interpretation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double value,  double std,  String unit,  String category,  String interpretation)  $default,) {final _that = this;
switch (_that) {
case _SoilValue():
return $default(_that.value,_that.std,_that.unit,_that.category,_that.interpretation);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double value,  double std,  String unit,  String category,  String interpretation)?  $default,) {final _that = this;
switch (_that) {
case _SoilValue() when $default != null:
return $default(_that.value,_that.std,_that.unit,_that.category,_that.interpretation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SoilValue implements SoilValue {
  const _SoilValue({required this.value, required this.std, this.unit = '', required this.category, required this.interpretation});
  factory _SoilValue.fromJson(Map<String, dynamic> json) => _$SoilValueFromJson(json);

@override final  double value;
@override final  double std;
@override@JsonKey() final  String unit;
@override final  String category;
@override final  String interpretation;

/// Create a copy of SoilValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SoilValueCopyWith<_SoilValue> get copyWith => __$SoilValueCopyWithImpl<_SoilValue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SoilValueToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SoilValue&&(identical(other.value, value) || other.value == value)&&(identical(other.std, std) || other.std == std)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.category, category) || other.category == category)&&(identical(other.interpretation, interpretation) || other.interpretation == interpretation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,std,unit,category,interpretation);
}

@override
String toString() {
    return 'SoilValue(value: $value, std: $std, unit: $unit, category: $category, interpretation: $interpretation)';
}


}

/// @nodoc
abstract mixin class _$SoilValueCopyWith<$Res> implements $SoilValueCopyWith<$Res> {
  factory _$SoilValueCopyWith(_SoilValue value, $Res Function(_SoilValue) _then) = __$SoilValueCopyWithImpl;
@override @useResult
$Res call({
 double value, double std, String unit, String category, String interpretation
});




}
/// @nodoc
class __$SoilValueCopyWithImpl<$Res>
    implements _$SoilValueCopyWith<$Res> {
  __$SoilValueCopyWithImpl(this._self, this._then);

  final _SoilValue _self;
  final $Res Function(_SoilValue) _then;

/// Create a copy of SoilValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? std = null,Object? unit = null,Object? category = null,Object? interpretation = null,}) {
  return _then(_SoilValue(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,std: null == std ? _self.std : std // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,interpretation: null == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SoilReport {

 String get nearestDistrict; Map<String, SoilValue> get values; bool get outsideSampledArea; double get nearestSampleKm; List<String> get warnings;
/// Create a copy of SoilReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoilReportCopyWith<SoilReport> get copyWith => _$SoilReportCopyWithImpl<SoilReport>(this as SoilReport, _$identity);

  /// Serializes this SoilReport to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SoilReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SoilReport&&(identical(other.nearestDistrict, _this.nearestDistrict) || other.nearestDistrict == _this.nearestDistrict)&&const DeepCollectionEquality().equals(other.values, _this.values)&&(identical(other.outsideSampledArea, _this.outsideSampledArea) || other.outsideSampledArea == _this.outsideSampledArea)&&(identical(other.nearestSampleKm, _this.nearestSampleKm) || other.nearestSampleKm == _this.nearestSampleKm)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SoilReport;
  return Object.hash(runtimeType,_this.nearestDistrict,const DeepCollectionEquality().hash(_this.values),_this.outsideSampledArea,_this.nearestSampleKm,const DeepCollectionEquality().hash(_this.warnings));
}

@override
String toString() {
  final _this = this as SoilReport;
  return 'SoilReport(nearestDistrict: ${_this.nearestDistrict}, values: ${_this.values}, outsideSampledArea: ${_this.outsideSampledArea}, nearestSampleKm: ${_this.nearestSampleKm}, warnings: ${_this.warnings})';
}


}

/// @nodoc
abstract mixin class $SoilReportCopyWith<$Res>  {
  factory $SoilReportCopyWith(SoilReport value, $Res Function(SoilReport) _then) = _$SoilReportCopyWithImpl;
@useResult
$Res call({
 String nearestDistrict, Map<String, SoilValue> values, bool outsideSampledArea, double nearestSampleKm, List<String> warnings
});




}
/// @nodoc
class _$SoilReportCopyWithImpl<$Res>
    implements $SoilReportCopyWith<$Res> {
  _$SoilReportCopyWithImpl(this._self, this._then);

  final SoilReport _self;
  final $Res Function(SoilReport) _then;

/// Create a copy of SoilReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nearestDistrict = null,Object? values = null,Object? outsideSampledArea = null,Object? nearestSampleKm = null,Object? warnings = null,}) {
  return _then(SoilReport(
nearestDistrict: null == nearestDistrict ? _self.nearestDistrict : nearestDistrict // ignore: cast_nullable_to_non_nullable
as String,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as Map<String, SoilValue>,outsideSampledArea: null == outsideSampledArea ? _self.outsideSampledArea : outsideSampledArea // ignore: cast_nullable_to_non_nullable
as bool,nearestSampleKm: null == nearestSampleKm ? _self.nearestSampleKm : nearestSampleKm // ignore: cast_nullable_to_non_nullable
as double,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SoilReport].
extension SoilReportPatterns on SoilReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SoilReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SoilReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SoilReport value)  $default,){
final _that = this;
switch (_that) {
case _SoilReport():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SoilReport value)?  $default,){
final _that = this;
switch (_that) {
case _SoilReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nearestDistrict,  Map<String, SoilValue> values,  bool outsideSampledArea,  double nearestSampleKm,  List<String> warnings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SoilReport() when $default != null:
return $default(_that.nearestDistrict,_that.values,_that.outsideSampledArea,_that.nearestSampleKm,_that.warnings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nearestDistrict,  Map<String, SoilValue> values,  bool outsideSampledArea,  double nearestSampleKm,  List<String> warnings)  $default,) {final _that = this;
switch (_that) {
case _SoilReport():
return $default(_that.nearestDistrict,_that.values,_that.outsideSampledArea,_that.nearestSampleKm,_that.warnings);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nearestDistrict,  Map<String, SoilValue> values,  bool outsideSampledArea,  double nearestSampleKm,  List<String> warnings)?  $default,) {final _that = this;
switch (_that) {
case _SoilReport() when $default != null:
return $default(_that.nearestDistrict,_that.values,_that.outsideSampledArea,_that.nearestSampleKm,_that.warnings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SoilReport implements SoilReport {
  const _SoilReport({required this.nearestDistrict, required  Map<String, SoilValue> values, required this.outsideSampledArea, required this.nearestSampleKm,  List<String> warnings = const <String>[]}): _values = values,_warnings = warnings;
  factory _SoilReport.fromJson(Map<String, dynamic> json) => _$SoilReportFromJson(json);

@override final  String nearestDistrict;
 final  Map<String, SoilValue> _values;
@override Map<String, SoilValue> get values {
  if (_values is EqualUnmodifiableMapView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_values);
}

@override final  bool outsideSampledArea;
@override final  double nearestSampleKm;
 final  List<String> _warnings;
@override@JsonKey() List<String> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}


/// Create a copy of SoilReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SoilReportCopyWith<_SoilReport> get copyWith => __$SoilReportCopyWithImpl<_SoilReport>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SoilReportToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SoilReport&&(identical(other.nearestDistrict, nearestDistrict) || other.nearestDistrict == nearestDistrict)&&const DeepCollectionEquality().equals(other.values, _values)&&(identical(other.outsideSampledArea, outsideSampledArea) || other.outsideSampledArea == outsideSampledArea)&&(identical(other.nearestSampleKm, nearestSampleKm) || other.nearestSampleKm == nearestSampleKm)&&const DeepCollectionEquality().equals(other.warnings, _warnings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,nearestDistrict,const DeepCollectionEquality().hash(_values),outsideSampledArea,nearestSampleKm,const DeepCollectionEquality().hash(_warnings));
}

@override
String toString() {
    return 'SoilReport(nearestDistrict: $nearestDistrict, values: $values, outsideSampledArea: $outsideSampledArea, nearestSampleKm: $nearestSampleKm, warnings: $warnings)';
}


}

/// @nodoc
abstract mixin class _$SoilReportCopyWith<$Res> implements $SoilReportCopyWith<$Res> {
  factory _$SoilReportCopyWith(_SoilReport value, $Res Function(_SoilReport) _then) = __$SoilReportCopyWithImpl;
@override @useResult
$Res call({
 String nearestDistrict, Map<String, SoilValue> values, bool outsideSampledArea, double nearestSampleKm, List<String> warnings
});




}
/// @nodoc
class __$SoilReportCopyWithImpl<$Res>
    implements _$SoilReportCopyWith<$Res> {
  __$SoilReportCopyWithImpl(this._self, this._then);

  final _SoilReport _self;
  final $Res Function(_SoilReport) _then;

/// Create a copy of SoilReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nearestDistrict = null,Object? values = null,Object? outsideSampledArea = null,Object? nearestSampleKm = null,Object? warnings = null,}) {
  return _then(_SoilReport(
nearestDistrict: null == nearestDistrict ? _self.nearestDistrict : nearestDistrict // ignore: cast_nullable_to_non_nullable
as String,values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as Map<String, SoilValue>,outsideSampledArea: null == outsideSampledArea ? _self.outsideSampledArea : outsideSampledArea // ignore: cast_nullable_to_non_nullable
as bool,nearestSampleKm: null == nearestSampleKm ? _self.nearestSampleKm : nearestSampleKm // ignore: cast_nullable_to_non_nullable
as double,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$GridCell {

 double get lat; double get lon; double get ph; double get nitrogenPct; double get moisturePct; bool get insideSampledArea; double? get predYieldTHa; double? get suitabilityIndex;
/// Create a copy of GridCell
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GridCellCopyWith<GridCell> get copyWith => _$GridCellCopyWithImpl<GridCell>(this as GridCell, _$identity);

  /// Serializes this GridCell to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GridCell;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GridCell&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&(identical(other.ph, _this.ph) || other.ph == _this.ph)&&(identical(other.nitrogenPct, _this.nitrogenPct) || other.nitrogenPct == _this.nitrogenPct)&&(identical(other.moisturePct, _this.moisturePct) || other.moisturePct == _this.moisturePct)&&(identical(other.insideSampledArea, _this.insideSampledArea) || other.insideSampledArea == _this.insideSampledArea)&&(identical(other.predYieldTHa, _this.predYieldTHa) || other.predYieldTHa == _this.predYieldTHa)&&(identical(other.suitabilityIndex, _this.suitabilityIndex) || other.suitabilityIndex == _this.suitabilityIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GridCell;
  return Object.hash(runtimeType,_this.lat,_this.lon,_this.ph,_this.nitrogenPct,_this.moisturePct,_this.insideSampledArea,_this.predYieldTHa,_this.suitabilityIndex);
}

@override
String toString() {
  final _this = this as GridCell;
  return 'GridCell(lat: ${_this.lat}, lon: ${_this.lon}, ph: ${_this.ph}, nitrogenPct: ${_this.nitrogenPct}, moisturePct: ${_this.moisturePct}, insideSampledArea: ${_this.insideSampledArea}, predYieldTHa: ${_this.predYieldTHa}, suitabilityIndex: ${_this.suitabilityIndex})';
}


}

/// @nodoc
abstract mixin class $GridCellCopyWith<$Res>  {
  factory $GridCellCopyWith(GridCell value, $Res Function(GridCell) _then) = _$GridCellCopyWithImpl;
@useResult
$Res call({
 double lat, double lon, double ph, double nitrogenPct, double moisturePct, bool insideSampledArea, double? predYieldTHa, double? suitabilityIndex
});




}
/// @nodoc
class _$GridCellCopyWithImpl<$Res>
    implements $GridCellCopyWith<$Res> {
  _$GridCellCopyWithImpl(this._self, this._then);

  final GridCell _self;
  final $Res Function(GridCell) _then;

/// Create a copy of GridCell
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = null,Object? lon = null,Object? ph = null,Object? nitrogenPct = null,Object? moisturePct = null,Object? insideSampledArea = null,Object? predYieldTHa = freezed,Object? suitabilityIndex = freezed,}) {
  return _then(GridCell(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,ph: null == ph ? _self.ph : ph // ignore: cast_nullable_to_non_nullable
as double,nitrogenPct: null == nitrogenPct ? _self.nitrogenPct : nitrogenPct // ignore: cast_nullable_to_non_nullable
as double,moisturePct: null == moisturePct ? _self.moisturePct : moisturePct // ignore: cast_nullable_to_non_nullable
as double,insideSampledArea: null == insideSampledArea ? _self.insideSampledArea : insideSampledArea // ignore: cast_nullable_to_non_nullable
as bool,predYieldTHa: freezed == predYieldTHa ? _self.predYieldTHa : predYieldTHa // ignore: cast_nullable_to_non_nullable
as double?,suitabilityIndex: freezed == suitabilityIndex ? _self.suitabilityIndex : suitabilityIndex // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [GridCell].
extension GridCellPatterns on GridCell {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GridCell value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GridCell() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GridCell value)  $default,){
final _that = this;
switch (_that) {
case _GridCell():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GridCell value)?  $default,){
final _that = this;
switch (_that) {
case _GridCell() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double lat,  double lon,  double ph,  double nitrogenPct,  double moisturePct,  bool insideSampledArea,  double? predYieldTHa,  double? suitabilityIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GridCell() when $default != null:
return $default(_that.lat,_that.lon,_that.ph,_that.nitrogenPct,_that.moisturePct,_that.insideSampledArea,_that.predYieldTHa,_that.suitabilityIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double lat,  double lon,  double ph,  double nitrogenPct,  double moisturePct,  bool insideSampledArea,  double? predYieldTHa,  double? suitabilityIndex)  $default,) {final _that = this;
switch (_that) {
case _GridCell():
return $default(_that.lat,_that.lon,_that.ph,_that.nitrogenPct,_that.moisturePct,_that.insideSampledArea,_that.predYieldTHa,_that.suitabilityIndex);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double lat,  double lon,  double ph,  double nitrogenPct,  double moisturePct,  bool insideSampledArea,  double? predYieldTHa,  double? suitabilityIndex)?  $default,) {final _that = this;
switch (_that) {
case _GridCell() when $default != null:
return $default(_that.lat,_that.lon,_that.ph,_that.nitrogenPct,_that.moisturePct,_that.insideSampledArea,_that.predYieldTHa,_that.suitabilityIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GridCell implements GridCell {
  const _GridCell({required this.lat, required this.lon, required this.ph, required this.nitrogenPct, required this.moisturePct, required this.insideSampledArea, this.predYieldTHa, this.suitabilityIndex});
  factory _GridCell.fromJson(Map<String, dynamic> json) => _$GridCellFromJson(json);

@override final  double lat;
@override final  double lon;
@override final  double ph;
@override final  double nitrogenPct;
@override final  double moisturePct;
@override final  bool insideSampledArea;
@override final  double? predYieldTHa;
@override final  double? suitabilityIndex;

/// Create a copy of GridCell
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GridCellCopyWith<_GridCell> get copyWith => __$GridCellCopyWithImpl<_GridCell>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GridCellToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GridCell&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&(identical(other.ph, ph) || other.ph == ph)&&(identical(other.nitrogenPct, nitrogenPct) || other.nitrogenPct == nitrogenPct)&&(identical(other.moisturePct, moisturePct) || other.moisturePct == moisturePct)&&(identical(other.insideSampledArea, insideSampledArea) || other.insideSampledArea == insideSampledArea)&&(identical(other.predYieldTHa, predYieldTHa) || other.predYieldTHa == predYieldTHa)&&(identical(other.suitabilityIndex, suitabilityIndex) || other.suitabilityIndex == suitabilityIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lat,lon,ph,nitrogenPct,moisturePct,insideSampledArea,predYieldTHa,suitabilityIndex);
}

@override
String toString() {
    return 'GridCell(lat: $lat, lon: $lon, ph: $ph, nitrogenPct: $nitrogenPct, moisturePct: $moisturePct, insideSampledArea: $insideSampledArea, predYieldTHa: $predYieldTHa, suitabilityIndex: $suitabilityIndex)';
}


}

/// @nodoc
abstract mixin class _$GridCellCopyWith<$Res> implements $GridCellCopyWith<$Res> {
  factory _$GridCellCopyWith(_GridCell value, $Res Function(_GridCell) _then) = __$GridCellCopyWithImpl;
@override @useResult
$Res call({
 double lat, double lon, double ph, double nitrogenPct, double moisturePct, bool insideSampledArea, double? predYieldTHa, double? suitabilityIndex
});




}
/// @nodoc
class __$GridCellCopyWithImpl<$Res>
    implements _$GridCellCopyWith<$Res> {
  __$GridCellCopyWithImpl(this._self, this._then);

  final _GridCell _self;
  final $Res Function(_GridCell) _then;

/// Create a copy of GridCell
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lon = null,Object? ph = null,Object? nitrogenPct = null,Object? moisturePct = null,Object? insideSampledArea = null,Object? predYieldTHa = freezed,Object? suitabilityIndex = freezed,}) {
  return _then(_GridCell(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,ph: null == ph ? _self.ph : ph // ignore: cast_nullable_to_non_nullable
as double,nitrogenPct: null == nitrogenPct ? _self.nitrogenPct : nitrogenPct // ignore: cast_nullable_to_non_nullable
as double,moisturePct: null == moisturePct ? _self.moisturePct : moisturePct // ignore: cast_nullable_to_non_nullable
as double,insideSampledArea: null == insideSampledArea ? _self.insideSampledArea : insideSampledArea // ignore: cast_nullable_to_non_nullable
as bool,predYieldTHa: freezed == predYieldTHa ? _self.predYieldTHa : predYieldTHa // ignore: cast_nullable_to_non_nullable
as double?,suitabilityIndex: freezed == suitabilityIndex ? _self.suitabilityIndex : suitabilityIndex // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$SoilGrid {

 double get latStep; double get lonStep; List<GridCell> get cells;
/// Create a copy of SoilGrid
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoilGridCopyWith<SoilGrid> get copyWith => _$SoilGridCopyWithImpl<SoilGrid>(this as SoilGrid, _$identity);

  /// Serializes this SoilGrid to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SoilGrid;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SoilGrid&&(identical(other.latStep, _this.latStep) || other.latStep == _this.latStep)&&(identical(other.lonStep, _this.lonStep) || other.lonStep == _this.lonStep)&&const DeepCollectionEquality().equals(other.cells, _this.cells));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SoilGrid;
  return Object.hash(runtimeType,_this.latStep,_this.lonStep,const DeepCollectionEquality().hash(_this.cells));
}

@override
String toString() {
  final _this = this as SoilGrid;
  return 'SoilGrid(latStep: ${_this.latStep}, lonStep: ${_this.lonStep}, cells: ${_this.cells})';
}


}

/// @nodoc
abstract mixin class $SoilGridCopyWith<$Res>  {
  factory $SoilGridCopyWith(SoilGrid value, $Res Function(SoilGrid) _then) = _$SoilGridCopyWithImpl;
@useResult
$Res call({
 double latStep, double lonStep, List<GridCell> cells
});




}
/// @nodoc
class _$SoilGridCopyWithImpl<$Res>
    implements $SoilGridCopyWith<$Res> {
  _$SoilGridCopyWithImpl(this._self, this._then);

  final SoilGrid _self;
  final $Res Function(SoilGrid) _then;

/// Create a copy of SoilGrid
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? latStep = null,Object? lonStep = null,Object? cells = null,}) {
  return _then(SoilGrid(
latStep: null == latStep ? _self.latStep : latStep // ignore: cast_nullable_to_non_nullable
as double,lonStep: null == lonStep ? _self.lonStep : lonStep // ignore: cast_nullable_to_non_nullable
as double,cells: null == cells ? _self.cells : cells // ignore: cast_nullable_to_non_nullable
as List<GridCell>,
  ));
}

}


/// Adds pattern-matching-related methods to [SoilGrid].
extension SoilGridPatterns on SoilGrid {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SoilGrid value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SoilGrid() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SoilGrid value)  $default,){
final _that = this;
switch (_that) {
case _SoilGrid():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SoilGrid value)?  $default,){
final _that = this;
switch (_that) {
case _SoilGrid() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double latStep,  double lonStep,  List<GridCell> cells)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SoilGrid() when $default != null:
return $default(_that.latStep,_that.lonStep,_that.cells);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double latStep,  double lonStep,  List<GridCell> cells)  $default,) {final _that = this;
switch (_that) {
case _SoilGrid():
return $default(_that.latStep,_that.lonStep,_that.cells);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double latStep,  double lonStep,  List<GridCell> cells)?  $default,) {final _that = this;
switch (_that) {
case _SoilGrid() when $default != null:
return $default(_that.latStep,_that.lonStep,_that.cells);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SoilGrid implements SoilGrid {
  const _SoilGrid({required this.latStep, required this.lonStep, required  List<GridCell> cells}): _cells = cells;
  factory _SoilGrid.fromJson(Map<String, dynamic> json) => _$SoilGridFromJson(json);

@override final  double latStep;
@override final  double lonStep;
 final  List<GridCell> _cells;
@override List<GridCell> get cells {
  if (_cells is EqualUnmodifiableListView) return _cells;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cells);
}


/// Create a copy of SoilGrid
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SoilGridCopyWith<_SoilGrid> get copyWith => __$SoilGridCopyWithImpl<_SoilGrid>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SoilGridToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SoilGrid&&(identical(other.latStep, latStep) || other.latStep == latStep)&&(identical(other.lonStep, lonStep) || other.lonStep == lonStep)&&const DeepCollectionEquality().equals(other.cells, _cells));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,latStep,lonStep,const DeepCollectionEquality().hash(_cells));
}

@override
String toString() {
    return 'SoilGrid(latStep: $latStep, lonStep: $lonStep, cells: $cells)';
}


}

/// @nodoc
abstract mixin class _$SoilGridCopyWith<$Res> implements $SoilGridCopyWith<$Res> {
  factory _$SoilGridCopyWith(_SoilGrid value, $Res Function(_SoilGrid) _then) = __$SoilGridCopyWithImpl;
@override @useResult
$Res call({
 double latStep, double lonStep, List<GridCell> cells
});




}
/// @nodoc
class __$SoilGridCopyWithImpl<$Res>
    implements _$SoilGridCopyWith<$Res> {
  __$SoilGridCopyWithImpl(this._self, this._then);

  final _SoilGrid _self;
  final $Res Function(_SoilGrid) _then;

/// Create a copy of SoilGrid
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? latStep = null,Object? lonStep = null,Object? cells = null,}) {
  return _then(_SoilGrid(
latStep: null == latStep ? _self.latStep : latStep // ignore: cast_nullable_to_non_nullable
as double,lonStep: null == lonStep ? _self.lonStep : lonStep // ignore: cast_nullable_to_non_nullable
as double,cells: null == cells ? _self._cells : cells // ignore: cast_nullable_to_non_nullable
as List<GridCell>,
  ));
}


}


/// @nodoc
mixin _$Band {

 double get low; double get median; double get high;
/// Create a copy of Band
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BandCopyWith<Band> get copyWith => _$BandCopyWithImpl<Band>(this as Band, _$identity);

  /// Serializes this Band to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Band;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Band&&(identical(other.low, _this.low) || other.low == _this.low)&&(identical(other.median, _this.median) || other.median == _this.median)&&(identical(other.high, _this.high) || other.high == _this.high));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Band;
  return Object.hash(runtimeType,_this.low,_this.median,_this.high);
}

@override
String toString() {
  final _this = this as Band;
  return 'Band(low: ${_this.low}, median: ${_this.median}, high: ${_this.high})';
}


}

/// @nodoc
abstract mixin class $BandCopyWith<$Res>  {
  factory $BandCopyWith(Band value, $Res Function(Band) _then) = _$BandCopyWithImpl;
@useResult
$Res call({
 double low, double median, double high
});




}
/// @nodoc
class _$BandCopyWithImpl<$Res>
    implements $BandCopyWith<$Res> {
  _$BandCopyWithImpl(this._self, this._then);

  final Band _self;
  final $Res Function(Band) _then;

/// Create a copy of Band
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? low = null,Object? median = null,Object? high = null,}) {
  return _then(Band(
low: null == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as double,median: null == median ? _self.median : median // ignore: cast_nullable_to_non_nullable
as double,high: null == high ? _self.high : high // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Band].
extension BandPatterns on Band {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Band value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Band() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Band value)  $default,){
final _that = this;
switch (_that) {
case _Band():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Band value)?  $default,){
final _that = this;
switch (_that) {
case _Band() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double low,  double median,  double high)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Band() when $default != null:
return $default(_that.low,_that.median,_that.high);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double low,  double median,  double high)  $default,) {final _that = this;
switch (_that) {
case _Band():
return $default(_that.low,_that.median,_that.high);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double low,  double median,  double high)?  $default,) {final _that = this;
switch (_that) {
case _Band() when $default != null:
return $default(_that.low,_that.median,_that.high);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Band implements Band {
  const _Band({required this.low, required this.median, required this.high});
  factory _Band.fromJson(Map<String, dynamic> json) => _$BandFromJson(json);

@override final  double low;
@override final  double median;
@override final  double high;

/// Create a copy of Band
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BandCopyWith<_Band> get copyWith => __$BandCopyWithImpl<_Band>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BandToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Band&&(identical(other.low, low) || other.low == low)&&(identical(other.median, median) || other.median == median)&&(identical(other.high, high) || other.high == high));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,low,median,high);
}

@override
String toString() {
    return 'Band(low: $low, median: $median, high: $high)';
}


}

/// @nodoc
abstract mixin class _$BandCopyWith<$Res> implements $BandCopyWith<$Res> {
  factory _$BandCopyWith(_Band value, $Res Function(_Band) _then) = __$BandCopyWithImpl;
@override @useResult
$Res call({
 double low, double median, double high
});




}
/// @nodoc
class __$BandCopyWithImpl<$Res>
    implements _$BandCopyWith<$Res> {
  __$BandCopyWithImpl(this._self, this._then);

  final _Band _self;
  final $Res Function(_Band) _then;

/// Create a copy of Band
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? low = null,Object? median = null,Object? high = null,}) {
  return _then(_Band(
low: null == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as double,median: null == median ? _self.median : median // ignore: cast_nullable_to_non_nullable
as double,high: null == high ? _self.high : high // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$CropSuitability {

 String get crop; int get rank; double get suitabilityIndex; String get rating; String get season;@JsonKey(name: 'yield_t_ha') Band get yieldTHa;
/// Create a copy of CropSuitability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CropSuitabilityCopyWith<CropSuitability> get copyWith => _$CropSuitabilityCopyWithImpl<CropSuitability>(this as CropSuitability, _$identity);

  /// Serializes this CropSuitability to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CropSuitability;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CropSuitability&&(identical(other.crop, _this.crop) || other.crop == _this.crop)&&(identical(other.rank, _this.rank) || other.rank == _this.rank)&&(identical(other.suitabilityIndex, _this.suitabilityIndex) || other.suitabilityIndex == _this.suitabilityIndex)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.yieldTHa, _this.yieldTHa) || other.yieldTHa == _this.yieldTHa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CropSuitability;
  return Object.hash(runtimeType,_this.crop,_this.rank,_this.suitabilityIndex,_this.rating,_this.season,_this.yieldTHa);
}

@override
String toString() {
  final _this = this as CropSuitability;
  return 'CropSuitability(crop: ${_this.crop}, rank: ${_this.rank}, suitabilityIndex: ${_this.suitabilityIndex}, rating: ${_this.rating}, season: ${_this.season}, yieldTHa: ${_this.yieldTHa})';
}


}

/// @nodoc
abstract mixin class $CropSuitabilityCopyWith<$Res>  {
  factory $CropSuitabilityCopyWith(CropSuitability value, $Res Function(CropSuitability) _then) = _$CropSuitabilityCopyWithImpl;
@useResult
$Res call({
 String crop, int rank, double suitabilityIndex, String rating, String season,@JsonKey(name: 'yield_t_ha') Band yieldTHa
});


$BandCopyWith<$Res> get yieldTHa;

}
/// @nodoc
class _$CropSuitabilityCopyWithImpl<$Res>
    implements $CropSuitabilityCopyWith<$Res> {
  _$CropSuitabilityCopyWithImpl(this._self, this._then);

  final CropSuitability _self;
  final $Res Function(CropSuitability) _then;

/// Create a copy of CropSuitability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crop = null,Object? rank = null,Object? suitabilityIndex = null,Object? rating = null,Object? season = null,Object? yieldTHa = null,}) {
  return _then(CropSuitability(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,suitabilityIndex: null == suitabilityIndex ? _self.suitabilityIndex : suitabilityIndex // ignore: cast_nullable_to_non_nullable
as double,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as String,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,yieldTHa: null == yieldTHa ? _self.yieldTHa : yieldTHa // ignore: cast_nullable_to_non_nullable
as Band,
  ));
}
/// Create a copy of CropSuitability
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BandCopyWith<$Res> get yieldTHa {
  
  return $BandCopyWith<$Res>(_self.yieldTHa, (value) {
    return _then(_self.copyWith(yieldTHa: value));
  });
}
}


/// Adds pattern-matching-related methods to [CropSuitability].
extension CropSuitabilityPatterns on CropSuitability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CropSuitability value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CropSuitability() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CropSuitability value)  $default,){
final _that = this;
switch (_that) {
case _CropSuitability():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CropSuitability value)?  $default,){
final _that = this;
switch (_that) {
case _CropSuitability() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String crop,  int rank,  double suitabilityIndex,  String rating,  String season, @JsonKey(name: 'yield_t_ha')  Band yieldTHa)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CropSuitability() when $default != null:
return $default(_that.crop,_that.rank,_that.suitabilityIndex,_that.rating,_that.season,_that.yieldTHa);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String crop,  int rank,  double suitabilityIndex,  String rating,  String season, @JsonKey(name: 'yield_t_ha')  Band yieldTHa)  $default,) {final _that = this;
switch (_that) {
case _CropSuitability():
return $default(_that.crop,_that.rank,_that.suitabilityIndex,_that.rating,_that.season,_that.yieldTHa);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String crop,  int rank,  double suitabilityIndex,  String rating,  String season, @JsonKey(name: 'yield_t_ha')  Band yieldTHa)?  $default,) {final _that = this;
switch (_that) {
case _CropSuitability() when $default != null:
return $default(_that.crop,_that.rank,_that.suitabilityIndex,_that.rating,_that.season,_that.yieldTHa);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CropSuitability implements CropSuitability {
  const _CropSuitability({required this.crop, required this.rank, required this.suitabilityIndex, required this.rating, required this.season, @JsonKey(name: 'yield_t_ha') required this.yieldTHa});
  factory _CropSuitability.fromJson(Map<String, dynamic> json) => _$CropSuitabilityFromJson(json);

@override final  String crop;
@override final  int rank;
@override final  double suitabilityIndex;
@override final  String rating;
@override final  String season;
@override@JsonKey(name: 'yield_t_ha') final  Band yieldTHa;

/// Create a copy of CropSuitability
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CropSuitabilityCopyWith<_CropSuitability> get copyWith => __$CropSuitabilityCopyWithImpl<_CropSuitability>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CropSuitabilityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CropSuitability&&(identical(other.crop, crop) || other.crop == crop)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.suitabilityIndex, suitabilityIndex) || other.suitabilityIndex == suitabilityIndex)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.season, season) || other.season == season)&&(identical(other.yieldTHa, yieldTHa) || other.yieldTHa == yieldTHa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,crop,rank,suitabilityIndex,rating,season,yieldTHa);
}

@override
String toString() {
    return 'CropSuitability(crop: $crop, rank: $rank, suitabilityIndex: $suitabilityIndex, rating: $rating, season: $season, yieldTHa: $yieldTHa)';
}


}

/// @nodoc
abstract mixin class _$CropSuitabilityCopyWith<$Res> implements $CropSuitabilityCopyWith<$Res> {
  factory _$CropSuitabilityCopyWith(_CropSuitability value, $Res Function(_CropSuitability) _then) = __$CropSuitabilityCopyWithImpl;
@override @useResult
$Res call({
 String crop, int rank, double suitabilityIndex, String rating, String season,@JsonKey(name: 'yield_t_ha') Band yieldTHa
});


@override $BandCopyWith<$Res> get yieldTHa;

}
/// @nodoc
class __$CropSuitabilityCopyWithImpl<$Res>
    implements _$CropSuitabilityCopyWith<$Res> {
  __$CropSuitabilityCopyWithImpl(this._self, this._then);

  final _CropSuitability _self;
  final $Res Function(_CropSuitability) _then;

/// Create a copy of CropSuitability
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crop = null,Object? rank = null,Object? suitabilityIndex = null,Object? rating = null,Object? season = null,Object? yieldTHa = null,}) {
  return _then(_CropSuitability(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,suitabilityIndex: null == suitabilityIndex ? _self.suitabilityIndex : suitabilityIndex // ignore: cast_nullable_to_non_nullable
as double,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as String,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,yieldTHa: null == yieldTHa ? _self.yieldTHa : yieldTHa // ignore: cast_nullable_to_non_nullable
as Band,
  ));
}

/// Create a copy of CropSuitability
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BandCopyWith<$Res> get yieldTHa {
  
  return $BandCopyWith<$Res>(_self.yieldTHa, (value) {
    return _then(_self.copyWith(yieldTHa: value));
  });
}
}


/// @nodoc
mixin _$Suitability {

 String get district; int get forecastYear; List<CropSuitability> get crops; List<String> get warnings;
/// Create a copy of Suitability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuitabilityCopyWith<Suitability> get copyWith => _$SuitabilityCopyWithImpl<Suitability>(this as Suitability, _$identity);

  /// Serializes this Suitability to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Suitability;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Suitability&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.forecastYear, _this.forecastYear) || other.forecastYear == _this.forecastYear)&&const DeepCollectionEquality().equals(other.crops, _this.crops)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Suitability;
  return Object.hash(runtimeType,_this.district,_this.forecastYear,const DeepCollectionEquality().hash(_this.crops),const DeepCollectionEquality().hash(_this.warnings));
}

@override
String toString() {
  final _this = this as Suitability;
  return 'Suitability(district: ${_this.district}, forecastYear: ${_this.forecastYear}, crops: ${_this.crops}, warnings: ${_this.warnings})';
}


}

/// @nodoc
abstract mixin class $SuitabilityCopyWith<$Res>  {
  factory $SuitabilityCopyWith(Suitability value, $Res Function(Suitability) _then) = _$SuitabilityCopyWithImpl;
@useResult
$Res call({
 String district, int forecastYear, List<CropSuitability> crops, List<String> warnings
});




}
/// @nodoc
class _$SuitabilityCopyWithImpl<$Res>
    implements $SuitabilityCopyWith<$Res> {
  _$SuitabilityCopyWithImpl(this._self, this._then);

  final Suitability _self;
  final $Res Function(Suitability) _then;

/// Create a copy of Suitability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? district = null,Object? forecastYear = null,Object? crops = null,Object? warnings = null,}) {
  return _then(Suitability(
district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,forecastYear: null == forecastYear ? _self.forecastYear : forecastYear // ignore: cast_nullable_to_non_nullable
as int,crops: null == crops ? _self.crops : crops // ignore: cast_nullable_to_non_nullable
as List<CropSuitability>,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Suitability].
extension SuitabilityPatterns on Suitability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Suitability value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Suitability() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Suitability value)  $default,){
final _that = this;
switch (_that) {
case _Suitability():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Suitability value)?  $default,){
final _that = this;
switch (_that) {
case _Suitability() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String district,  int forecastYear,  List<CropSuitability> crops,  List<String> warnings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Suitability() when $default != null:
return $default(_that.district,_that.forecastYear,_that.crops,_that.warnings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String district,  int forecastYear,  List<CropSuitability> crops,  List<String> warnings)  $default,) {final _that = this;
switch (_that) {
case _Suitability():
return $default(_that.district,_that.forecastYear,_that.crops,_that.warnings);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String district,  int forecastYear,  List<CropSuitability> crops,  List<String> warnings)?  $default,) {final _that = this;
switch (_that) {
case _Suitability() when $default != null:
return $default(_that.district,_that.forecastYear,_that.crops,_that.warnings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Suitability implements Suitability {
  const _Suitability({required this.district, required this.forecastYear, required  List<CropSuitability> crops,  List<String> warnings = const <String>[]}): _crops = crops,_warnings = warnings;
  factory _Suitability.fromJson(Map<String, dynamic> json) => _$SuitabilityFromJson(json);

@override final  String district;
@override final  int forecastYear;
 final  List<CropSuitability> _crops;
@override List<CropSuitability> get crops {
  if (_crops is EqualUnmodifiableListView) return _crops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_crops);
}

 final  List<String> _warnings;
@override@JsonKey() List<String> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}


/// Create a copy of Suitability
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SuitabilityCopyWith<_Suitability> get copyWith => __$SuitabilityCopyWithImpl<_Suitability>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SuitabilityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Suitability&&(identical(other.district, district) || other.district == district)&&(identical(other.forecastYear, forecastYear) || other.forecastYear == forecastYear)&&const DeepCollectionEquality().equals(other.crops, _crops)&&const DeepCollectionEquality().equals(other.warnings, _warnings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,district,forecastYear,const DeepCollectionEquality().hash(_crops),const DeepCollectionEquality().hash(_warnings));
}

@override
String toString() {
    return 'Suitability(district: $district, forecastYear: $forecastYear, crops: $crops, warnings: $warnings)';
}


}

/// @nodoc
abstract mixin class _$SuitabilityCopyWith<$Res> implements $SuitabilityCopyWith<$Res> {
  factory _$SuitabilityCopyWith(_Suitability value, $Res Function(_Suitability) _then) = __$SuitabilityCopyWithImpl;
@override @useResult
$Res call({
 String district, int forecastYear, List<CropSuitability> crops, List<String> warnings
});




}
/// @nodoc
class __$SuitabilityCopyWithImpl<$Res>
    implements _$SuitabilityCopyWith<$Res> {
  __$SuitabilityCopyWithImpl(this._self, this._then);

  final _Suitability _self;
  final $Res Function(_Suitability) _then;

/// Create a copy of Suitability
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? district = null,Object? forecastYear = null,Object? crops = null,Object? warnings = null,}) {
  return _then(_Suitability(
district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,forecastYear: null == forecastYear ? _self.forecastYear : forecastYear // ignore: cast_nullable_to_non_nullable
as int,crops: null == crops ? _self._crops : crops // ignore: cast_nullable_to_non_nullable
as List<CropSuitability>,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$Driver {

 String get feature; String get label; String get unit; double get value;@JsonKey(name: 'contribution_t_ha') double get contributionTHa; String get text;
/// Create a copy of Driver
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverCopyWith<Driver> get copyWith => _$DriverCopyWithImpl<Driver>(this as Driver, _$identity);

  /// Serializes this Driver to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Driver;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Driver&&(identical(other.feature, _this.feature) || other.feature == _this.feature)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.contributionTHa, _this.contributionTHa) || other.contributionTHa == _this.contributionTHa)&&(identical(other.text, _this.text) || other.text == _this.text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Driver;
  return Object.hash(runtimeType,_this.feature,_this.label,_this.unit,_this.value,_this.contributionTHa,_this.text);
}

@override
String toString() {
  final _this = this as Driver;
  return 'Driver(feature: ${_this.feature}, label: ${_this.label}, unit: ${_this.unit}, value: ${_this.value}, contributionTHa: ${_this.contributionTHa}, text: ${_this.text})';
}


}

/// @nodoc
abstract mixin class $DriverCopyWith<$Res>  {
  factory $DriverCopyWith(Driver value, $Res Function(Driver) _then) = _$DriverCopyWithImpl;
@useResult
$Res call({
 String feature, String label, String unit, double value,@JsonKey(name: 'contribution_t_ha') double contributionTHa, String text
});




}
/// @nodoc
class _$DriverCopyWithImpl<$Res>
    implements $DriverCopyWith<$Res> {
  _$DriverCopyWithImpl(this._self, this._then);

  final Driver _self;
  final $Res Function(Driver) _then;

/// Create a copy of Driver
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? feature = null,Object? label = null,Object? unit = null,Object? value = null,Object? contributionTHa = null,Object? text = null,}) {
  return _then(Driver(
feature: null == feature ? _self.feature : feature // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,contributionTHa: null == contributionTHa ? _self.contributionTHa : contributionTHa // ignore: cast_nullable_to_non_nullable
as double,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Driver].
extension DriverPatterns on Driver {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Driver value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Driver() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Driver value)  $default,){
final _that = this;
switch (_that) {
case _Driver():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Driver value)?  $default,){
final _that = this;
switch (_that) {
case _Driver() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String feature,  String label,  String unit,  double value, @JsonKey(name: 'contribution_t_ha')  double contributionTHa,  String text)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Driver() when $default != null:
return $default(_that.feature,_that.label,_that.unit,_that.value,_that.contributionTHa,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String feature,  String label,  String unit,  double value, @JsonKey(name: 'contribution_t_ha')  double contributionTHa,  String text)  $default,) {final _that = this;
switch (_that) {
case _Driver():
return $default(_that.feature,_that.label,_that.unit,_that.value,_that.contributionTHa,_that.text);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String feature,  String label,  String unit,  double value, @JsonKey(name: 'contribution_t_ha')  double contributionTHa,  String text)?  $default,) {final _that = this;
switch (_that) {
case _Driver() when $default != null:
return $default(_that.feature,_that.label,_that.unit,_that.value,_that.contributionTHa,_that.text);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Driver implements Driver {
  const _Driver({required this.feature, required this.label, this.unit = '', required this.value, @JsonKey(name: 'contribution_t_ha') required this.contributionTHa, required this.text});
  factory _Driver.fromJson(Map<String, dynamic> json) => _$DriverFromJson(json);

@override final  String feature;
@override final  String label;
@override@JsonKey() final  String unit;
@override final  double value;
@override@JsonKey(name: 'contribution_t_ha') final  double contributionTHa;
@override final  String text;

/// Create a copy of Driver
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverCopyWith<_Driver> get copyWith => __$DriverCopyWithImpl<_Driver>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DriverToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Driver&&(identical(other.feature, feature) || other.feature == feature)&&(identical(other.label, label) || other.label == label)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.value, value) || other.value == value)&&(identical(other.contributionTHa, contributionTHa) || other.contributionTHa == contributionTHa)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,feature,label,unit,value,contributionTHa,text);
}

@override
String toString() {
    return 'Driver(feature: $feature, label: $label, unit: $unit, value: $value, contributionTHa: $contributionTHa, text: $text)';
}


}

/// @nodoc
abstract mixin class _$DriverCopyWith<$Res> implements $DriverCopyWith<$Res> {
  factory _$DriverCopyWith(_Driver value, $Res Function(_Driver) _then) = __$DriverCopyWithImpl;
@override @useResult
$Res call({
 String feature, String label, String unit, double value,@JsonKey(name: 'contribution_t_ha') double contributionTHa, String text
});




}
/// @nodoc
class __$DriverCopyWithImpl<$Res>
    implements _$DriverCopyWith<$Res> {
  __$DriverCopyWithImpl(this._self, this._then);

  final _Driver _self;
  final $Res Function(_Driver) _then;

/// Create a copy of Driver
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? feature = null,Object? label = null,Object? unit = null,Object? value = null,Object? contributionTHa = null,Object? text = null,}) {
  return _then(_Driver(
feature: null == feature ? _self.feature : feature // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,contributionTHa: null == contributionTHa ? _self.contributionTHa : contributionTHa // ignore: cast_nullable_to_non_nullable
as double,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$FeatureSource {

 String get climate; String get soil; String get lags;
/// Create a copy of FeatureSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeatureSourceCopyWith<FeatureSource> get copyWith => _$FeatureSourceCopyWithImpl<FeatureSource>(this as FeatureSource, _$identity);

  /// Serializes this FeatureSource to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FeatureSource;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeatureSource&&(identical(other.climate, _this.climate) || other.climate == _this.climate)&&(identical(other.soil, _this.soil) || other.soil == _this.soil)&&(identical(other.lags, _this.lags) || other.lags == _this.lags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FeatureSource;
  return Object.hash(runtimeType,_this.climate,_this.soil,_this.lags);
}

@override
String toString() {
  final _this = this as FeatureSource;
  return 'FeatureSource(climate: ${_this.climate}, soil: ${_this.soil}, lags: ${_this.lags})';
}


}

/// @nodoc
abstract mixin class $FeatureSourceCopyWith<$Res>  {
  factory $FeatureSourceCopyWith(FeatureSource value, $Res Function(FeatureSource) _then) = _$FeatureSourceCopyWithImpl;
@useResult
$Res call({
 String climate, String soil, String lags
});




}
/// @nodoc
class _$FeatureSourceCopyWithImpl<$Res>
    implements $FeatureSourceCopyWith<$Res> {
  _$FeatureSourceCopyWithImpl(this._self, this._then);

  final FeatureSource _self;
  final $Res Function(FeatureSource) _then;

/// Create a copy of FeatureSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? climate = null,Object? soil = null,Object? lags = null,}) {
  return _then(FeatureSource(
climate: null == climate ? _self.climate : climate // ignore: cast_nullable_to_non_nullable
as String,soil: null == soil ? _self.soil : soil // ignore: cast_nullable_to_non_nullable
as String,lags: null == lags ? _self.lags : lags // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FeatureSource].
extension FeatureSourcePatterns on FeatureSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeatureSource value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeatureSource() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeatureSource value)  $default,){
final _that = this;
switch (_that) {
case _FeatureSource():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeatureSource value)?  $default,){
final _that = this;
switch (_that) {
case _FeatureSource() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String climate,  String soil,  String lags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeatureSource() when $default != null:
return $default(_that.climate,_that.soil,_that.lags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String climate,  String soil,  String lags)  $default,) {final _that = this;
switch (_that) {
case _FeatureSource():
return $default(_that.climate,_that.soil,_that.lags);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String climate,  String soil,  String lags)?  $default,) {final _that = this;
switch (_that) {
case _FeatureSource() when $default != null:
return $default(_that.climate,_that.soil,_that.lags);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeatureSource implements FeatureSource {
  const _FeatureSource({required this.climate, required this.soil, required this.lags});
  factory _FeatureSource.fromJson(Map<String, dynamic> json) => _$FeatureSourceFromJson(json);

@override final  String climate;
@override final  String soil;
@override final  String lags;

/// Create a copy of FeatureSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeatureSourceCopyWith<_FeatureSource> get copyWith => __$FeatureSourceCopyWithImpl<_FeatureSource>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeatureSourceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeatureSource&&(identical(other.climate, climate) || other.climate == climate)&&(identical(other.soil, soil) || other.soil == soil)&&(identical(other.lags, lags) || other.lags == lags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,climate,soil,lags);
}

@override
String toString() {
    return 'FeatureSource(climate: $climate, soil: $soil, lags: $lags)';
}


}

/// @nodoc
abstract mixin class _$FeatureSourceCopyWith<$Res> implements $FeatureSourceCopyWith<$Res> {
  factory _$FeatureSourceCopyWith(_FeatureSource value, $Res Function(_FeatureSource) _then) = __$FeatureSourceCopyWithImpl;
@override @useResult
$Res call({
 String climate, String soil, String lags
});




}
/// @nodoc
class __$FeatureSourceCopyWithImpl<$Res>
    implements _$FeatureSourceCopyWith<$Res> {
  __$FeatureSourceCopyWithImpl(this._self, this._then);

  final _FeatureSource _self;
  final $Res Function(_FeatureSource) _then;

/// Create a copy of FeatureSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? climate = null,Object? soil = null,Object? lags = null,}) {
  return _then(_FeatureSource(
climate: null == climate ? _self.climate : climate // ignore: cast_nullable_to_non_nullable
as String,soil: null == soil ? _self.soil : soil // ignore: cast_nullable_to_non_nullable
as String,lags: null == lags ? _self.lags : lags // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$YieldForecast {

 String get crop; String get district; int get year; double get low; double get median; double get high; double get point; String get pointModel; List<Driver> get drivers; FeatureSource get featureSource; List<String> get warnings;
/// Create a copy of YieldForecast
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$YieldForecastCopyWith<YieldForecast> get copyWith => _$YieldForecastCopyWithImpl<YieldForecast>(this as YieldForecast, _$identity);

  /// Serializes this YieldForecast to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as YieldForecast;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is YieldForecast&&(identical(other.crop, _this.crop) || other.crop == _this.crop)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.low, _this.low) || other.low == _this.low)&&(identical(other.median, _this.median) || other.median == _this.median)&&(identical(other.high, _this.high) || other.high == _this.high)&&(identical(other.point, _this.point) || other.point == _this.point)&&(identical(other.pointModel, _this.pointModel) || other.pointModel == _this.pointModel)&&const DeepCollectionEquality().equals(other.drivers, _this.drivers)&&(identical(other.featureSource, _this.featureSource) || other.featureSource == _this.featureSource)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as YieldForecast;
  return Object.hash(runtimeType,_this.crop,_this.district,_this.year,_this.low,_this.median,_this.high,_this.point,_this.pointModel,const DeepCollectionEquality().hash(_this.drivers),_this.featureSource,const DeepCollectionEquality().hash(_this.warnings));
}

@override
String toString() {
  final _this = this as YieldForecast;
  return 'YieldForecast(crop: ${_this.crop}, district: ${_this.district}, year: ${_this.year}, low: ${_this.low}, median: ${_this.median}, high: ${_this.high}, point: ${_this.point}, pointModel: ${_this.pointModel}, drivers: ${_this.drivers}, featureSource: ${_this.featureSource}, warnings: ${_this.warnings})';
}


}

/// @nodoc
abstract mixin class $YieldForecastCopyWith<$Res>  {
  factory $YieldForecastCopyWith(YieldForecast value, $Res Function(YieldForecast) _then) = _$YieldForecastCopyWithImpl;
@useResult
$Res call({
 String crop, String district, int year, double low, double median, double high, double point, String pointModel, List<Driver> drivers, FeatureSource featureSource, List<String> warnings
});


$FeatureSourceCopyWith<$Res> get featureSource;

}
/// @nodoc
class _$YieldForecastCopyWithImpl<$Res>
    implements $YieldForecastCopyWith<$Res> {
  _$YieldForecastCopyWithImpl(this._self, this._then);

  final YieldForecast _self;
  final $Res Function(YieldForecast) _then;

/// Create a copy of YieldForecast
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crop = null,Object? district = null,Object? year = null,Object? low = null,Object? median = null,Object? high = null,Object? point = null,Object? pointModel = null,Object? drivers = null,Object? featureSource = null,Object? warnings = null,}) {
  return _then(YieldForecast(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,low: null == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as double,median: null == median ? _self.median : median // ignore: cast_nullable_to_non_nullable
as double,high: null == high ? _self.high : high // ignore: cast_nullable_to_non_nullable
as double,point: null == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as double,pointModel: null == pointModel ? _self.pointModel : pointModel // ignore: cast_nullable_to_non_nullable
as String,drivers: null == drivers ? _self.drivers : drivers // ignore: cast_nullable_to_non_nullable
as List<Driver>,featureSource: null == featureSource ? _self.featureSource : featureSource // ignore: cast_nullable_to_non_nullable
as FeatureSource,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of YieldForecast
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FeatureSourceCopyWith<$Res> get featureSource {
  
  return $FeatureSourceCopyWith<$Res>(_self.featureSource, (value) {
    return _then(_self.copyWith(featureSource: value));
  });
}
}


/// Adds pattern-matching-related methods to [YieldForecast].
extension YieldForecastPatterns on YieldForecast {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _YieldForecast value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _YieldForecast() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _YieldForecast value)  $default,){
final _that = this;
switch (_that) {
case _YieldForecast():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _YieldForecast value)?  $default,){
final _that = this;
switch (_that) {
case _YieldForecast() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String crop,  String district,  int year,  double low,  double median,  double high,  double point,  String pointModel,  List<Driver> drivers,  FeatureSource featureSource,  List<String> warnings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _YieldForecast() when $default != null:
return $default(_that.crop,_that.district,_that.year,_that.low,_that.median,_that.high,_that.point,_that.pointModel,_that.drivers,_that.featureSource,_that.warnings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String crop,  String district,  int year,  double low,  double median,  double high,  double point,  String pointModel,  List<Driver> drivers,  FeatureSource featureSource,  List<String> warnings)  $default,) {final _that = this;
switch (_that) {
case _YieldForecast():
return $default(_that.crop,_that.district,_that.year,_that.low,_that.median,_that.high,_that.point,_that.pointModel,_that.drivers,_that.featureSource,_that.warnings);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String crop,  String district,  int year,  double low,  double median,  double high,  double point,  String pointModel,  List<Driver> drivers,  FeatureSource featureSource,  List<String> warnings)?  $default,) {final _that = this;
switch (_that) {
case _YieldForecast() when $default != null:
return $default(_that.crop,_that.district,_that.year,_that.low,_that.median,_that.high,_that.point,_that.pointModel,_that.drivers,_that.featureSource,_that.warnings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _YieldForecast implements YieldForecast {
  const _YieldForecast({required this.crop, required this.district, required this.year, required this.low, required this.median, required this.high, required this.point, required this.pointModel, required  List<Driver> drivers, required this.featureSource,  List<String> warnings = const <String>[]}): _drivers = drivers,_warnings = warnings;
  factory _YieldForecast.fromJson(Map<String, dynamic> json) => _$YieldForecastFromJson(json);

@override final  String crop;
@override final  String district;
@override final  int year;
@override final  double low;
@override final  double median;
@override final  double high;
@override final  double point;
@override final  String pointModel;
 final  List<Driver> _drivers;
@override List<Driver> get drivers {
  if (_drivers is EqualUnmodifiableListView) return _drivers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drivers);
}

@override final  FeatureSource featureSource;
 final  List<String> _warnings;
@override@JsonKey() List<String> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}


/// Create a copy of YieldForecast
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$YieldForecastCopyWith<_YieldForecast> get copyWith => __$YieldForecastCopyWithImpl<_YieldForecast>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$YieldForecastToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _YieldForecast&&(identical(other.crop, crop) || other.crop == crop)&&(identical(other.district, district) || other.district == district)&&(identical(other.year, year) || other.year == year)&&(identical(other.low, low) || other.low == low)&&(identical(other.median, median) || other.median == median)&&(identical(other.high, high) || other.high == high)&&(identical(other.point, point) || other.point == point)&&(identical(other.pointModel, pointModel) || other.pointModel == pointModel)&&const DeepCollectionEquality().equals(other.drivers, _drivers)&&(identical(other.featureSource, featureSource) || other.featureSource == featureSource)&&const DeepCollectionEquality().equals(other.warnings, _warnings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,crop,district,year,low,median,high,point,pointModel,const DeepCollectionEquality().hash(_drivers),featureSource,const DeepCollectionEquality().hash(_warnings));
}

@override
String toString() {
    return 'YieldForecast(crop: $crop, district: $district, year: $year, low: $low, median: $median, high: $high, point: $point, pointModel: $pointModel, drivers: $drivers, featureSource: $featureSource, warnings: $warnings)';
}


}

/// @nodoc
abstract mixin class _$YieldForecastCopyWith<$Res> implements $YieldForecastCopyWith<$Res> {
  factory _$YieldForecastCopyWith(_YieldForecast value, $Res Function(_YieldForecast) _then) = __$YieldForecastCopyWithImpl;
@override @useResult
$Res call({
 String crop, String district, int year, double low, double median, double high, double point, String pointModel, List<Driver> drivers, FeatureSource featureSource, List<String> warnings
});


@override $FeatureSourceCopyWith<$Res> get featureSource;

}
/// @nodoc
class __$YieldForecastCopyWithImpl<$Res>
    implements _$YieldForecastCopyWith<$Res> {
  __$YieldForecastCopyWithImpl(this._self, this._then);

  final _YieldForecast _self;
  final $Res Function(_YieldForecast) _then;

/// Create a copy of YieldForecast
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crop = null,Object? district = null,Object? year = null,Object? low = null,Object? median = null,Object? high = null,Object? point = null,Object? pointModel = null,Object? drivers = null,Object? featureSource = null,Object? warnings = null,}) {
  return _then(_YieldForecast(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,low: null == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as double,median: null == median ? _self.median : median // ignore: cast_nullable_to_non_nullable
as double,high: null == high ? _self.high : high // ignore: cast_nullable_to_non_nullable
as double,point: null == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as double,pointModel: null == pointModel ? _self.pointModel : pointModel // ignore: cast_nullable_to_non_nullable
as String,drivers: null == drivers ? _self._drivers : drivers // ignore: cast_nullable_to_non_nullable
as List<Driver>,featureSource: null == featureSource ? _self.featureSource : featureSource // ignore: cast_nullable_to_non_nullable
as FeatureSource,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of YieldForecast
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FeatureSourceCopyWith<$Res> get featureSource {
  
  return $FeatureSourceCopyWith<$Res>(_self.featureSource, (value) {
    return _then(_self.copyWith(featureSource: value));
  });
}
}


/// @nodoc
mixin _$AllocationRow {

 String get crop; double get acres; double get share; double get costPkr;@JsonKey(name: 'water_m3') double get waterM3; double get expectedProfit; String get yieldSource;
/// Create a copy of AllocationRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AllocationRowCopyWith<AllocationRow> get copyWith => _$AllocationRowCopyWithImpl<AllocationRow>(this as AllocationRow, _$identity);

  /// Serializes this AllocationRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AllocationRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AllocationRow&&(identical(other.crop, _this.crop) || other.crop == _this.crop)&&(identical(other.acres, _this.acres) || other.acres == _this.acres)&&(identical(other.share, _this.share) || other.share == _this.share)&&(identical(other.costPkr, _this.costPkr) || other.costPkr == _this.costPkr)&&(identical(other.waterM3, _this.waterM3) || other.waterM3 == _this.waterM3)&&(identical(other.expectedProfit, _this.expectedProfit) || other.expectedProfit == _this.expectedProfit)&&(identical(other.yieldSource, _this.yieldSource) || other.yieldSource == _this.yieldSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AllocationRow;
  return Object.hash(runtimeType,_this.crop,_this.acres,_this.share,_this.costPkr,_this.waterM3,_this.expectedProfit,_this.yieldSource);
}

@override
String toString() {
  final _this = this as AllocationRow;
  return 'AllocationRow(crop: ${_this.crop}, acres: ${_this.acres}, share: ${_this.share}, costPkr: ${_this.costPkr}, waterM3: ${_this.waterM3}, expectedProfit: ${_this.expectedProfit}, yieldSource: ${_this.yieldSource})';
}


}

/// @nodoc
abstract mixin class $AllocationRowCopyWith<$Res>  {
  factory $AllocationRowCopyWith(AllocationRow value, $Res Function(AllocationRow) _then) = _$AllocationRowCopyWithImpl;
@useResult
$Res call({
 String crop, double acres, double share, double costPkr,@JsonKey(name: 'water_m3') double waterM3, double expectedProfit, String yieldSource
});




}
/// @nodoc
class _$AllocationRowCopyWithImpl<$Res>
    implements $AllocationRowCopyWith<$Res> {
  _$AllocationRowCopyWithImpl(this._self, this._then);

  final AllocationRow _self;
  final $Res Function(AllocationRow) _then;

/// Create a copy of AllocationRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crop = null,Object? acres = null,Object? share = null,Object? costPkr = null,Object? waterM3 = null,Object? expectedProfit = null,Object? yieldSource = null,}) {
  return _then(AllocationRow(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,acres: null == acres ? _self.acres : acres // ignore: cast_nullable_to_non_nullable
as double,share: null == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as double,costPkr: null == costPkr ? _self.costPkr : costPkr // ignore: cast_nullable_to_non_nullable
as double,waterM3: null == waterM3 ? _self.waterM3 : waterM3 // ignore: cast_nullable_to_non_nullable
as double,expectedProfit: null == expectedProfit ? _self.expectedProfit : expectedProfit // ignore: cast_nullable_to_non_nullable
as double,yieldSource: null == yieldSource ? _self.yieldSource : yieldSource // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AllocationRow].
extension AllocationRowPatterns on AllocationRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AllocationRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AllocationRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AllocationRow value)  $default,){
final _that = this;
switch (_that) {
case _AllocationRow():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AllocationRow value)?  $default,){
final _that = this;
switch (_that) {
case _AllocationRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String crop,  double acres,  double share,  double costPkr, @JsonKey(name: 'water_m3')  double waterM3,  double expectedProfit,  String yieldSource)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AllocationRow() when $default != null:
return $default(_that.crop,_that.acres,_that.share,_that.costPkr,_that.waterM3,_that.expectedProfit,_that.yieldSource);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String crop,  double acres,  double share,  double costPkr, @JsonKey(name: 'water_m3')  double waterM3,  double expectedProfit,  String yieldSource)  $default,) {final _that = this;
switch (_that) {
case _AllocationRow():
return $default(_that.crop,_that.acres,_that.share,_that.costPkr,_that.waterM3,_that.expectedProfit,_that.yieldSource);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String crop,  double acres,  double share,  double costPkr, @JsonKey(name: 'water_m3')  double waterM3,  double expectedProfit,  String yieldSource)?  $default,) {final _that = this;
switch (_that) {
case _AllocationRow() when $default != null:
return $default(_that.crop,_that.acres,_that.share,_that.costPkr,_that.waterM3,_that.expectedProfit,_that.yieldSource);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AllocationRow implements AllocationRow {
  const _AllocationRow({required this.crop, required this.acres, required this.share, required this.costPkr, @JsonKey(name: 'water_m3') required this.waterM3, required this.expectedProfit, required this.yieldSource});
  factory _AllocationRow.fromJson(Map<String, dynamic> json) => _$AllocationRowFromJson(json);

@override final  String crop;
@override final  double acres;
@override final  double share;
@override final  double costPkr;
@override@JsonKey(name: 'water_m3') final  double waterM3;
@override final  double expectedProfit;
@override final  String yieldSource;

/// Create a copy of AllocationRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AllocationRowCopyWith<_AllocationRow> get copyWith => __$AllocationRowCopyWithImpl<_AllocationRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AllocationRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AllocationRow&&(identical(other.crop, crop) || other.crop == crop)&&(identical(other.acres, acres) || other.acres == acres)&&(identical(other.share, share) || other.share == share)&&(identical(other.costPkr, costPkr) || other.costPkr == costPkr)&&(identical(other.waterM3, waterM3) || other.waterM3 == waterM3)&&(identical(other.expectedProfit, expectedProfit) || other.expectedProfit == expectedProfit)&&(identical(other.yieldSource, yieldSource) || other.yieldSource == yieldSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,crop,acres,share,costPkr,waterM3,expectedProfit,yieldSource);
}

@override
String toString() {
    return 'AllocationRow(crop: $crop, acres: $acres, share: $share, costPkr: $costPkr, waterM3: $waterM3, expectedProfit: $expectedProfit, yieldSource: $yieldSource)';
}


}

/// @nodoc
abstract mixin class _$AllocationRowCopyWith<$Res> implements $AllocationRowCopyWith<$Res> {
  factory _$AllocationRowCopyWith(_AllocationRow value, $Res Function(_AllocationRow) _then) = __$AllocationRowCopyWithImpl;
@override @useResult
$Res call({
 String crop, double acres, double share, double costPkr,@JsonKey(name: 'water_m3') double waterM3, double expectedProfit, String yieldSource
});




}
/// @nodoc
class __$AllocationRowCopyWithImpl<$Res>
    implements _$AllocationRowCopyWith<$Res> {
  __$AllocationRowCopyWithImpl(this._self, this._then);

  final _AllocationRow _self;
  final $Res Function(_AllocationRow) _then;

/// Create a copy of AllocationRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crop = null,Object? acres = null,Object? share = null,Object? costPkr = null,Object? waterM3 = null,Object? expectedProfit = null,Object? yieldSource = null,}) {
  return _then(_AllocationRow(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,acres: null == acres ? _self.acres : acres // ignore: cast_nullable_to_non_nullable
as double,share: null == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as double,costPkr: null == costPkr ? _self.costPkr : costPkr // ignore: cast_nullable_to_non_nullable
as double,waterM3: null == waterM3 ? _self.waterM3 : waterM3 // ignore: cast_nullable_to_non_nullable
as double,expectedProfit: null == expectedProfit ? _self.expectedProfit : expectedProfit // ignore: cast_nullable_to_non_nullable
as double,yieldSource: null == yieldSource ? _self.yieldSource : yieldSource // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AllocationTotals {

 double get acresUsed; double get acresIdle; double get capitalUsedPkr;@JsonKey(name: 'water_used_m3') double get waterUsedM3; double get expectedProfitPkr; double get profitLowPkr; double get profitMedianPkr; double get profitHighPkr;
/// Create a copy of AllocationTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AllocationTotalsCopyWith<AllocationTotals> get copyWith => _$AllocationTotalsCopyWithImpl<AllocationTotals>(this as AllocationTotals, _$identity);

  /// Serializes this AllocationTotals to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AllocationTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AllocationTotals&&(identical(other.acresUsed, _this.acresUsed) || other.acresUsed == _this.acresUsed)&&(identical(other.acresIdle, _this.acresIdle) || other.acresIdle == _this.acresIdle)&&(identical(other.capitalUsedPkr, _this.capitalUsedPkr) || other.capitalUsedPkr == _this.capitalUsedPkr)&&(identical(other.waterUsedM3, _this.waterUsedM3) || other.waterUsedM3 == _this.waterUsedM3)&&(identical(other.expectedProfitPkr, _this.expectedProfitPkr) || other.expectedProfitPkr == _this.expectedProfitPkr)&&(identical(other.profitLowPkr, _this.profitLowPkr) || other.profitLowPkr == _this.profitLowPkr)&&(identical(other.profitMedianPkr, _this.profitMedianPkr) || other.profitMedianPkr == _this.profitMedianPkr)&&(identical(other.profitHighPkr, _this.profitHighPkr) || other.profitHighPkr == _this.profitHighPkr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AllocationTotals;
  return Object.hash(runtimeType,_this.acresUsed,_this.acresIdle,_this.capitalUsedPkr,_this.waterUsedM3,_this.expectedProfitPkr,_this.profitLowPkr,_this.profitMedianPkr,_this.profitHighPkr);
}

@override
String toString() {
  final _this = this as AllocationTotals;
  return 'AllocationTotals(acresUsed: ${_this.acresUsed}, acresIdle: ${_this.acresIdle}, capitalUsedPkr: ${_this.capitalUsedPkr}, waterUsedM3: ${_this.waterUsedM3}, expectedProfitPkr: ${_this.expectedProfitPkr}, profitLowPkr: ${_this.profitLowPkr}, profitMedianPkr: ${_this.profitMedianPkr}, profitHighPkr: ${_this.profitHighPkr})';
}


}

/// @nodoc
abstract mixin class $AllocationTotalsCopyWith<$Res>  {
  factory $AllocationTotalsCopyWith(AllocationTotals value, $Res Function(AllocationTotals) _then) = _$AllocationTotalsCopyWithImpl;
@useResult
$Res call({
 double acresUsed, double acresIdle, double capitalUsedPkr,@JsonKey(name: 'water_used_m3') double waterUsedM3, double expectedProfitPkr, double profitLowPkr, double profitMedianPkr, double profitHighPkr
});




}
/// @nodoc
class _$AllocationTotalsCopyWithImpl<$Res>
    implements $AllocationTotalsCopyWith<$Res> {
  _$AllocationTotalsCopyWithImpl(this._self, this._then);

  final AllocationTotals _self;
  final $Res Function(AllocationTotals) _then;

/// Create a copy of AllocationTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? acresUsed = null,Object? acresIdle = null,Object? capitalUsedPkr = null,Object? waterUsedM3 = null,Object? expectedProfitPkr = null,Object? profitLowPkr = null,Object? profitMedianPkr = null,Object? profitHighPkr = null,}) {
  return _then(AllocationTotals(
acresUsed: null == acresUsed ? _self.acresUsed : acresUsed // ignore: cast_nullable_to_non_nullable
as double,acresIdle: null == acresIdle ? _self.acresIdle : acresIdle // ignore: cast_nullable_to_non_nullable
as double,capitalUsedPkr: null == capitalUsedPkr ? _self.capitalUsedPkr : capitalUsedPkr // ignore: cast_nullable_to_non_nullable
as double,waterUsedM3: null == waterUsedM3 ? _self.waterUsedM3 : waterUsedM3 // ignore: cast_nullable_to_non_nullable
as double,expectedProfitPkr: null == expectedProfitPkr ? _self.expectedProfitPkr : expectedProfitPkr // ignore: cast_nullable_to_non_nullable
as double,profitLowPkr: null == profitLowPkr ? _self.profitLowPkr : profitLowPkr // ignore: cast_nullable_to_non_nullable
as double,profitMedianPkr: null == profitMedianPkr ? _self.profitMedianPkr : profitMedianPkr // ignore: cast_nullable_to_non_nullable
as double,profitHighPkr: null == profitHighPkr ? _self.profitHighPkr : profitHighPkr // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [AllocationTotals].
extension AllocationTotalsPatterns on AllocationTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AllocationTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AllocationTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AllocationTotals value)  $default,){
final _that = this;
switch (_that) {
case _AllocationTotals():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AllocationTotals value)?  $default,){
final _that = this;
switch (_that) {
case _AllocationTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double acresUsed,  double acresIdle,  double capitalUsedPkr, @JsonKey(name: 'water_used_m3')  double waterUsedM3,  double expectedProfitPkr,  double profitLowPkr,  double profitMedianPkr,  double profitHighPkr)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AllocationTotals() when $default != null:
return $default(_that.acresUsed,_that.acresIdle,_that.capitalUsedPkr,_that.waterUsedM3,_that.expectedProfitPkr,_that.profitLowPkr,_that.profitMedianPkr,_that.profitHighPkr);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double acresUsed,  double acresIdle,  double capitalUsedPkr, @JsonKey(name: 'water_used_m3')  double waterUsedM3,  double expectedProfitPkr,  double profitLowPkr,  double profitMedianPkr,  double profitHighPkr)  $default,) {final _that = this;
switch (_that) {
case _AllocationTotals():
return $default(_that.acresUsed,_that.acresIdle,_that.capitalUsedPkr,_that.waterUsedM3,_that.expectedProfitPkr,_that.profitLowPkr,_that.profitMedianPkr,_that.profitHighPkr);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double acresUsed,  double acresIdle,  double capitalUsedPkr, @JsonKey(name: 'water_used_m3')  double waterUsedM3,  double expectedProfitPkr,  double profitLowPkr,  double profitMedianPkr,  double profitHighPkr)?  $default,) {final _that = this;
switch (_that) {
case _AllocationTotals() when $default != null:
return $default(_that.acresUsed,_that.acresIdle,_that.capitalUsedPkr,_that.waterUsedM3,_that.expectedProfitPkr,_that.profitLowPkr,_that.profitMedianPkr,_that.profitHighPkr);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AllocationTotals implements AllocationTotals {
  const _AllocationTotals({required this.acresUsed, required this.acresIdle, required this.capitalUsedPkr, @JsonKey(name: 'water_used_m3') required this.waterUsedM3, required this.expectedProfitPkr, required this.profitLowPkr, required this.profitMedianPkr, required this.profitHighPkr});
  factory _AllocationTotals.fromJson(Map<String, dynamic> json) => _$AllocationTotalsFromJson(json);

@override final  double acresUsed;
@override final  double acresIdle;
@override final  double capitalUsedPkr;
@override@JsonKey(name: 'water_used_m3') final  double waterUsedM3;
@override final  double expectedProfitPkr;
@override final  double profitLowPkr;
@override final  double profitMedianPkr;
@override final  double profitHighPkr;

/// Create a copy of AllocationTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AllocationTotalsCopyWith<_AllocationTotals> get copyWith => __$AllocationTotalsCopyWithImpl<_AllocationTotals>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AllocationTotalsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AllocationTotals&&(identical(other.acresUsed, acresUsed) || other.acresUsed == acresUsed)&&(identical(other.acresIdle, acresIdle) || other.acresIdle == acresIdle)&&(identical(other.capitalUsedPkr, capitalUsedPkr) || other.capitalUsedPkr == capitalUsedPkr)&&(identical(other.waterUsedM3, waterUsedM3) || other.waterUsedM3 == waterUsedM3)&&(identical(other.expectedProfitPkr, expectedProfitPkr) || other.expectedProfitPkr == expectedProfitPkr)&&(identical(other.profitLowPkr, profitLowPkr) || other.profitLowPkr == profitLowPkr)&&(identical(other.profitMedianPkr, profitMedianPkr) || other.profitMedianPkr == profitMedianPkr)&&(identical(other.profitHighPkr, profitHighPkr) || other.profitHighPkr == profitHighPkr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,acresUsed,acresIdle,capitalUsedPkr,waterUsedM3,expectedProfitPkr,profitLowPkr,profitMedianPkr,profitHighPkr);
}

@override
String toString() {
    return 'AllocationTotals(acresUsed: $acresUsed, acresIdle: $acresIdle, capitalUsedPkr: $capitalUsedPkr, waterUsedM3: $waterUsedM3, expectedProfitPkr: $expectedProfitPkr, profitLowPkr: $profitLowPkr, profitMedianPkr: $profitMedianPkr, profitHighPkr: $profitHighPkr)';
}


}

/// @nodoc
abstract mixin class _$AllocationTotalsCopyWith<$Res> implements $AllocationTotalsCopyWith<$Res> {
  factory _$AllocationTotalsCopyWith(_AllocationTotals value, $Res Function(_AllocationTotals) _then) = __$AllocationTotalsCopyWithImpl;
@override @useResult
$Res call({
 double acresUsed, double acresIdle, double capitalUsedPkr,@JsonKey(name: 'water_used_m3') double waterUsedM3, double expectedProfitPkr, double profitLowPkr, double profitMedianPkr, double profitHighPkr
});




}
/// @nodoc
class __$AllocationTotalsCopyWithImpl<$Res>
    implements _$AllocationTotalsCopyWith<$Res> {
  __$AllocationTotalsCopyWithImpl(this._self, this._then);

  final _AllocationTotals _self;
  final $Res Function(_AllocationTotals) _then;

/// Create a copy of AllocationTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? acresUsed = null,Object? acresIdle = null,Object? capitalUsedPkr = null,Object? waterUsedM3 = null,Object? expectedProfitPkr = null,Object? profitLowPkr = null,Object? profitMedianPkr = null,Object? profitHighPkr = null,}) {
  return _then(_AllocationTotals(
acresUsed: null == acresUsed ? _self.acresUsed : acresUsed // ignore: cast_nullable_to_non_nullable
as double,acresIdle: null == acresIdle ? _self.acresIdle : acresIdle // ignore: cast_nullable_to_non_nullable
as double,capitalUsedPkr: null == capitalUsedPkr ? _self.capitalUsedPkr : capitalUsedPkr // ignore: cast_nullable_to_non_nullable
as double,waterUsedM3: null == waterUsedM3 ? _self.waterUsedM3 : waterUsedM3 // ignore: cast_nullable_to_non_nullable
as double,expectedProfitPkr: null == expectedProfitPkr ? _self.expectedProfitPkr : expectedProfitPkr // ignore: cast_nullable_to_non_nullable
as double,profitLowPkr: null == profitLowPkr ? _self.profitLowPkr : profitLowPkr // ignore: cast_nullable_to_non_nullable
as double,profitMedianPkr: null == profitMedianPkr ? _self.profitMedianPkr : profitMedianPkr // ignore: cast_nullable_to_non_nullable
as double,profitHighPkr: null == profitHighPkr ? _self.profitHighPkr : profitHighPkr // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$PlanConstraint {

 String get name; String get kind; String? get crop; double get limit; double get used; bool get binding; double? get shadowPrice;
/// Create a copy of PlanConstraint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanConstraintCopyWith<PlanConstraint> get copyWith => _$PlanConstraintCopyWithImpl<PlanConstraint>(this as PlanConstraint, _$identity);

  /// Serializes this PlanConstraint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PlanConstraint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanConstraint&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.crop, _this.crop) || other.crop == _this.crop)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.used, _this.used) || other.used == _this.used)&&(identical(other.binding, _this.binding) || other.binding == _this.binding)&&(identical(other.shadowPrice, _this.shadowPrice) || other.shadowPrice == _this.shadowPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PlanConstraint;
  return Object.hash(runtimeType,_this.name,_this.kind,_this.crop,_this.limit,_this.used,_this.binding,_this.shadowPrice);
}

@override
String toString() {
  final _this = this as PlanConstraint;
  return 'PlanConstraint(name: ${_this.name}, kind: ${_this.kind}, crop: ${_this.crop}, limit: ${_this.limit}, used: ${_this.used}, binding: ${_this.binding}, shadowPrice: ${_this.shadowPrice})';
}


}

/// @nodoc
abstract mixin class $PlanConstraintCopyWith<$Res>  {
  factory $PlanConstraintCopyWith(PlanConstraint value, $Res Function(PlanConstraint) _then) = _$PlanConstraintCopyWithImpl;
@useResult
$Res call({
 String name, String kind, String? crop, double limit, double used, bool binding, double? shadowPrice
});




}
/// @nodoc
class _$PlanConstraintCopyWithImpl<$Res>
    implements $PlanConstraintCopyWith<$Res> {
  _$PlanConstraintCopyWithImpl(this._self, this._then);

  final PlanConstraint _self;
  final $Res Function(PlanConstraint) _then;

/// Create a copy of PlanConstraint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? kind = null,Object? crop = freezed,Object? limit = null,Object? used = null,Object? binding = null,Object? shadowPrice = freezed,}) {
  return _then(PlanConstraint(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,crop: freezed == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String?,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as double,used: null == used ? _self.used : used // ignore: cast_nullable_to_non_nullable
as double,binding: null == binding ? _self.binding : binding // ignore: cast_nullable_to_non_nullable
as bool,shadowPrice: freezed == shadowPrice ? _self.shadowPrice : shadowPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanConstraint].
extension PlanConstraintPatterns on PlanConstraint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanConstraint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanConstraint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanConstraint value)  $default,){
final _that = this;
switch (_that) {
case _PlanConstraint():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanConstraint value)?  $default,){
final _that = this;
switch (_that) {
case _PlanConstraint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String kind,  String? crop,  double limit,  double used,  bool binding,  double? shadowPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanConstraint() when $default != null:
return $default(_that.name,_that.kind,_that.crop,_that.limit,_that.used,_that.binding,_that.shadowPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String kind,  String? crop,  double limit,  double used,  bool binding,  double? shadowPrice)  $default,) {final _that = this;
switch (_that) {
case _PlanConstraint():
return $default(_that.name,_that.kind,_that.crop,_that.limit,_that.used,_that.binding,_that.shadowPrice);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String kind,  String? crop,  double limit,  double used,  bool binding,  double? shadowPrice)?  $default,) {final _that = this;
switch (_that) {
case _PlanConstraint() when $default != null:
return $default(_that.name,_that.kind,_that.crop,_that.limit,_that.used,_that.binding,_that.shadowPrice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanConstraint implements PlanConstraint {
  const _PlanConstraint({required this.name, required this.kind, this.crop, required this.limit, required this.used, required this.binding, this.shadowPrice});
  factory _PlanConstraint.fromJson(Map<String, dynamic> json) => _$PlanConstraintFromJson(json);

@override final  String name;
@override final  String kind;
@override final  String? crop;
@override final  double limit;
@override final  double used;
@override final  bool binding;
@override final  double? shadowPrice;

/// Create a copy of PlanConstraint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanConstraintCopyWith<_PlanConstraint> get copyWith => __$PlanConstraintCopyWithImpl<_PlanConstraint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanConstraintToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanConstraint&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.crop, crop) || other.crop == crop)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.used, used) || other.used == used)&&(identical(other.binding, binding) || other.binding == binding)&&(identical(other.shadowPrice, shadowPrice) || other.shadowPrice == shadowPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,kind,crop,limit,used,binding,shadowPrice);
}

@override
String toString() {
    return 'PlanConstraint(name: $name, kind: $kind, crop: $crop, limit: $limit, used: $used, binding: $binding, shadowPrice: $shadowPrice)';
}


}

/// @nodoc
abstract mixin class _$PlanConstraintCopyWith<$Res> implements $PlanConstraintCopyWith<$Res> {
  factory _$PlanConstraintCopyWith(_PlanConstraint value, $Res Function(_PlanConstraint) _then) = __$PlanConstraintCopyWithImpl;
@override @useResult
$Res call({
 String name, String kind, String? crop, double limit, double used, bool binding, double? shadowPrice
});




}
/// @nodoc
class __$PlanConstraintCopyWithImpl<$Res>
    implements _$PlanConstraintCopyWith<$Res> {
  __$PlanConstraintCopyWithImpl(this._self, this._then);

  final _PlanConstraint _self;
  final $Res Function(_PlanConstraint) _then;

/// Create a copy of PlanConstraint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? kind = null,Object? crop = freezed,Object? limit = null,Object? used = null,Object? binding = null,Object? shadowPrice = freezed,}) {
  return _then(_PlanConstraint(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,crop: freezed == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String?,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as double,used: null == used ? _self.used : used // ignore: cast_nullable_to_non_nullable
as double,binding: null == binding ? _self.binding : binding // ignore: cast_nullable_to_non_nullable
as bool,shadowPrice: freezed == shadowPrice ? _self.shadowPrice : shadowPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$AllocationPlan {

 String get status; String get message; String get season; String get district; List<AllocationRow> get allocation; AllocationTotals? get totals; List<PlanConstraint> get constraints; List<String> get notes; List<String> get assumptions;
/// Create a copy of AllocationPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AllocationPlanCopyWith<AllocationPlan> get copyWith => _$AllocationPlanCopyWithImpl<AllocationPlan>(this as AllocationPlan, _$identity);

  /// Serializes this AllocationPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AllocationPlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AllocationPlan&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.season, _this.season) || other.season == _this.season)&&(identical(other.district, _this.district) || other.district == _this.district)&&const DeepCollectionEquality().equals(other.allocation, _this.allocation)&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&const DeepCollectionEquality().equals(other.constraints, _this.constraints)&&const DeepCollectionEquality().equals(other.notes, _this.notes)&&const DeepCollectionEquality().equals(other.assumptions, _this.assumptions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AllocationPlan;
  return Object.hash(runtimeType,_this.status,_this.message,_this.season,_this.district,const DeepCollectionEquality().hash(_this.allocation),_this.totals,const DeepCollectionEquality().hash(_this.constraints),const DeepCollectionEquality().hash(_this.notes),const DeepCollectionEquality().hash(_this.assumptions));
}

@override
String toString() {
  final _this = this as AllocationPlan;
  return 'AllocationPlan(status: ${_this.status}, message: ${_this.message}, season: ${_this.season}, district: ${_this.district}, allocation: ${_this.allocation}, totals: ${_this.totals}, constraints: ${_this.constraints}, notes: ${_this.notes}, assumptions: ${_this.assumptions})';
}


}

/// @nodoc
abstract mixin class $AllocationPlanCopyWith<$Res>  {
  factory $AllocationPlanCopyWith(AllocationPlan value, $Res Function(AllocationPlan) _then) = _$AllocationPlanCopyWithImpl;
@useResult
$Res call({
 String status, String message, String season, String district, List<AllocationRow> allocation, AllocationTotals? totals, List<PlanConstraint> constraints, List<String> notes, List<String> assumptions
});


$AllocationTotalsCopyWith<$Res>? get totals;

}
/// @nodoc
class _$AllocationPlanCopyWithImpl<$Res>
    implements $AllocationPlanCopyWith<$Res> {
  _$AllocationPlanCopyWithImpl(this._self, this._then);

  final AllocationPlan _self;
  final $Res Function(AllocationPlan) _then;

/// Create a copy of AllocationPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? message = null,Object? season = null,Object? district = null,Object? allocation = null,Object? totals = freezed,Object? constraints = null,Object? notes = null,Object? assumptions = null,}) {
  return _then(AllocationPlan(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,allocation: null == allocation ? _self.allocation : allocation // ignore: cast_nullable_to_non_nullable
as List<AllocationRow>,totals: freezed == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as AllocationTotals?,constraints: null == constraints ? _self.constraints : constraints // ignore: cast_nullable_to_non_nullable
as List<PlanConstraint>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,assumptions: null == assumptions ? _self.assumptions : assumptions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of AllocationPlan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AllocationTotalsCopyWith<$Res>? get totals {
    if (_self.totals == null) {
    return null;
  }

  return $AllocationTotalsCopyWith<$Res>(_self.totals!, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// Adds pattern-matching-related methods to [AllocationPlan].
extension AllocationPlanPatterns on AllocationPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AllocationPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AllocationPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AllocationPlan value)  $default,){
final _that = this;
switch (_that) {
case _AllocationPlan():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AllocationPlan value)?  $default,){
final _that = this;
switch (_that) {
case _AllocationPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String message,  String season,  String district,  List<AllocationRow> allocation,  AllocationTotals? totals,  List<PlanConstraint> constraints,  List<String> notes,  List<String> assumptions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AllocationPlan() when $default != null:
return $default(_that.status,_that.message,_that.season,_that.district,_that.allocation,_that.totals,_that.constraints,_that.notes,_that.assumptions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String message,  String season,  String district,  List<AllocationRow> allocation,  AllocationTotals? totals,  List<PlanConstraint> constraints,  List<String> notes,  List<String> assumptions)  $default,) {final _that = this;
switch (_that) {
case _AllocationPlan():
return $default(_that.status,_that.message,_that.season,_that.district,_that.allocation,_that.totals,_that.constraints,_that.notes,_that.assumptions);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String message,  String season,  String district,  List<AllocationRow> allocation,  AllocationTotals? totals,  List<PlanConstraint> constraints,  List<String> notes,  List<String> assumptions)?  $default,) {final _that = this;
switch (_that) {
case _AllocationPlan() when $default != null:
return $default(_that.status,_that.message,_that.season,_that.district,_that.allocation,_that.totals,_that.constraints,_that.notes,_that.assumptions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AllocationPlan implements AllocationPlan {
  const _AllocationPlan({required this.status, this.message = '', required this.season, required this.district, required  List<AllocationRow> allocation, this.totals, required  List<PlanConstraint> constraints,  List<String> notes = const <String>[],  List<String> assumptions = const <String>[]}): _allocation = allocation,_constraints = constraints,_notes = notes,_assumptions = assumptions;
  factory _AllocationPlan.fromJson(Map<String, dynamic> json) => _$AllocationPlanFromJson(json);

@override final  String status;
@override@JsonKey() final  String message;
@override final  String season;
@override final  String district;
 final  List<AllocationRow> _allocation;
@override List<AllocationRow> get allocation {
  if (_allocation is EqualUnmodifiableListView) return _allocation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_allocation);
}

@override final  AllocationTotals? totals;
 final  List<PlanConstraint> _constraints;
@override List<PlanConstraint> get constraints {
  if (_constraints is EqualUnmodifiableListView) return _constraints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_constraints);
}

 final  List<String> _notes;
@override@JsonKey() List<String> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}

 final  List<String> _assumptions;
@override@JsonKey() List<String> get assumptions {
  if (_assumptions is EqualUnmodifiableListView) return _assumptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_assumptions);
}


/// Create a copy of AllocationPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AllocationPlanCopyWith<_AllocationPlan> get copyWith => __$AllocationPlanCopyWithImpl<_AllocationPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AllocationPlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AllocationPlan&&(identical(other.status, status) || other.status == status)&&(identical(other.message, message) || other.message == message)&&(identical(other.season, season) || other.season == season)&&(identical(other.district, district) || other.district == district)&&const DeepCollectionEquality().equals(other.allocation, _allocation)&&(identical(other.totals, totals) || other.totals == totals)&&const DeepCollectionEquality().equals(other.constraints, _constraints)&&const DeepCollectionEquality().equals(other.notes, _notes)&&const DeepCollectionEquality().equals(other.assumptions, _assumptions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,message,season,district,const DeepCollectionEquality().hash(_allocation),totals,const DeepCollectionEquality().hash(_constraints),const DeepCollectionEquality().hash(_notes),const DeepCollectionEquality().hash(_assumptions));
}

@override
String toString() {
    return 'AllocationPlan(status: $status, message: $message, season: $season, district: $district, allocation: $allocation, totals: $totals, constraints: $constraints, notes: $notes, assumptions: $assumptions)';
}


}

/// @nodoc
abstract mixin class _$AllocationPlanCopyWith<$Res> implements $AllocationPlanCopyWith<$Res> {
  factory _$AllocationPlanCopyWith(_AllocationPlan value, $Res Function(_AllocationPlan) _then) = __$AllocationPlanCopyWithImpl;
@override @useResult
$Res call({
 String status, String message, String season, String district, List<AllocationRow> allocation, AllocationTotals? totals, List<PlanConstraint> constraints, List<String> notes, List<String> assumptions
});


@override $AllocationTotalsCopyWith<$Res>? get totals;

}
/// @nodoc
class __$AllocationPlanCopyWithImpl<$Res>
    implements _$AllocationPlanCopyWith<$Res> {
  __$AllocationPlanCopyWithImpl(this._self, this._then);

  final _AllocationPlan _self;
  final $Res Function(_AllocationPlan) _then;

/// Create a copy of AllocationPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? message = null,Object? season = null,Object? district = null,Object? allocation = null,Object? totals = freezed,Object? constraints = null,Object? notes = null,Object? assumptions = null,}) {
  return _then(_AllocationPlan(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,allocation: null == allocation ? _self._allocation : allocation // ignore: cast_nullable_to_non_nullable
as List<AllocationRow>,totals: freezed == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as AllocationTotals?,constraints: null == constraints ? _self._constraints : constraints // ignore: cast_nullable_to_non_nullable
as List<PlanConstraint>,notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<String>,assumptions: null == assumptions ? _self._assumptions : assumptions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of AllocationPlan
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AllocationTotalsCopyWith<$Res>? get totals {
    if (_self.totals == null) {
    return null;
  }

  return $AllocationTotalsCopyWith<$Res>(_self.totals!, (value) {
    return _then(_self.copyWith(totals: value));
  });
}
}


/// @nodoc
mixin _$RouteGeometry {

 List<List<double>> get coordinates;
/// Create a copy of RouteGeometry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteGeometryCopyWith<RouteGeometry> get copyWith => _$RouteGeometryCopyWithImpl<RouteGeometry>(this as RouteGeometry, _$identity);

  /// Serializes this RouteGeometry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteGeometry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteGeometry&&const DeepCollectionEquality().equals(other.coordinates, _this.coordinates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteGeometry;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.coordinates));
}

@override
String toString() {
  final _this = this as RouteGeometry;
  return 'RouteGeometry(coordinates: ${_this.coordinates})';
}


}

/// @nodoc
abstract mixin class $RouteGeometryCopyWith<$Res>  {
  factory $RouteGeometryCopyWith(RouteGeometry value, $Res Function(RouteGeometry) _then) = _$RouteGeometryCopyWithImpl;
@useResult
$Res call({
 List<List<double>> coordinates
});




}
/// @nodoc
class _$RouteGeometryCopyWithImpl<$Res>
    implements $RouteGeometryCopyWith<$Res> {
  _$RouteGeometryCopyWithImpl(this._self, this._then);

  final RouteGeometry _self;
  final $Res Function(RouteGeometry) _then;

/// Create a copy of RouteGeometry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? coordinates = null,}) {
  return _then(RouteGeometry(
coordinates: null == coordinates ? _self.coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as List<List<double>>,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteGeometry].
extension RouteGeometryPatterns on RouteGeometry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteGeometry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteGeometry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteGeometry value)  $default,){
final _that = this;
switch (_that) {
case _RouteGeometry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteGeometry value)?  $default,){
final _that = this;
switch (_that) {
case _RouteGeometry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<List<double>> coordinates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteGeometry() when $default != null:
return $default(_that.coordinates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<List<double>> coordinates)  $default,) {final _that = this;
switch (_that) {
case _RouteGeometry():
return $default(_that.coordinates);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<List<double>> coordinates)?  $default,) {final _that = this;
switch (_that) {
case _RouteGeometry() when $default != null:
return $default(_that.coordinates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteGeometry implements RouteGeometry {
  const _RouteGeometry({required  List<List<double>> coordinates}): _coordinates = coordinates;
  factory _RouteGeometry.fromJson(Map<String, dynamic> json) => _$RouteGeometryFromJson(json);

 final  List<List<double>> _coordinates;
@override List<List<double>> get coordinates {
  if (_coordinates is EqualUnmodifiableListView) return _coordinates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_coordinates);
}


/// Create a copy of RouteGeometry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteGeometryCopyWith<_RouteGeometry> get copyWith => __$RouteGeometryCopyWithImpl<_RouteGeometry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteGeometryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteGeometry&&const DeepCollectionEquality().equals(other.coordinates, _coordinates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_coordinates));
}

@override
String toString() {
    return 'RouteGeometry(coordinates: $coordinates)';
}


}

/// @nodoc
abstract mixin class _$RouteGeometryCopyWith<$Res> implements $RouteGeometryCopyWith<$Res> {
  factory _$RouteGeometryCopyWith(_RouteGeometry value, $Res Function(_RouteGeometry) _then) = __$RouteGeometryCopyWithImpl;
@override @useResult
$Res call({
 List<List<double>> coordinates
});




}
/// @nodoc
class __$RouteGeometryCopyWithImpl<$Res>
    implements _$RouteGeometryCopyWith<$Res> {
  __$RouteGeometryCopyWithImpl(this._self, this._then);

  final _RouteGeometry _self;
  final $Res Function(_RouteGeometry) _then;

/// Create a copy of RouteGeometry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? coordinates = null,}) {
  return _then(_RouteGeometry(
coordinates: null == coordinates ? _self._coordinates : coordinates // ignore: cast_nullable_to_non_nullable
as List<List<double>>,
  ));
}


}


/// @nodoc
mixin _$RouteInfo {

 RouteGeometry get geometry; double get distanceKm; double get durationH; String get eta; double get avgRoughness; double get valueLostPct; double get transportCostPkr; List<String> get bestFor;
/// Create a copy of RouteInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteInfoCopyWith<RouteInfo> get copyWith => _$RouteInfoCopyWithImpl<RouteInfo>(this as RouteInfo, _$identity);

  /// Serializes this RouteInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteInfo&&(identical(other.geometry, _this.geometry) || other.geometry == _this.geometry)&&(identical(other.distanceKm, _this.distanceKm) || other.distanceKm == _this.distanceKm)&&(identical(other.durationH, _this.durationH) || other.durationH == _this.durationH)&&(identical(other.eta, _this.eta) || other.eta == _this.eta)&&(identical(other.avgRoughness, _this.avgRoughness) || other.avgRoughness == _this.avgRoughness)&&(identical(other.valueLostPct, _this.valueLostPct) || other.valueLostPct == _this.valueLostPct)&&(identical(other.transportCostPkr, _this.transportCostPkr) || other.transportCostPkr == _this.transportCostPkr)&&const DeepCollectionEquality().equals(other.bestFor, _this.bestFor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteInfo;
  return Object.hash(runtimeType,_this.geometry,_this.distanceKm,_this.durationH,_this.eta,_this.avgRoughness,_this.valueLostPct,_this.transportCostPkr,const DeepCollectionEquality().hash(_this.bestFor));
}

@override
String toString() {
  final _this = this as RouteInfo;
  return 'RouteInfo(geometry: ${_this.geometry}, distanceKm: ${_this.distanceKm}, durationH: ${_this.durationH}, eta: ${_this.eta}, avgRoughness: ${_this.avgRoughness}, valueLostPct: ${_this.valueLostPct}, transportCostPkr: ${_this.transportCostPkr}, bestFor: ${_this.bestFor})';
}


}

/// @nodoc
abstract mixin class $RouteInfoCopyWith<$Res>  {
  factory $RouteInfoCopyWith(RouteInfo value, $Res Function(RouteInfo) _then) = _$RouteInfoCopyWithImpl;
@useResult
$Res call({
 RouteGeometry geometry, double distanceKm, double durationH, String eta, double avgRoughness, double valueLostPct, double transportCostPkr, List<String> bestFor
});


$RouteGeometryCopyWith<$Res> get geometry;

}
/// @nodoc
class _$RouteInfoCopyWithImpl<$Res>
    implements $RouteInfoCopyWith<$Res> {
  _$RouteInfoCopyWithImpl(this._self, this._then);

  final RouteInfo _self;
  final $Res Function(RouteInfo) _then;

/// Create a copy of RouteInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? geometry = null,Object? distanceKm = null,Object? durationH = null,Object? eta = null,Object? avgRoughness = null,Object? valueLostPct = null,Object? transportCostPkr = null,Object? bestFor = null,}) {
  return _then(RouteInfo(
geometry: null == geometry ? _self.geometry : geometry // ignore: cast_nullable_to_non_nullable
as RouteGeometry,distanceKm: null == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double,durationH: null == durationH ? _self.durationH : durationH // ignore: cast_nullable_to_non_nullable
as double,eta: null == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as String,avgRoughness: null == avgRoughness ? _self.avgRoughness : avgRoughness // ignore: cast_nullable_to_non_nullable
as double,valueLostPct: null == valueLostPct ? _self.valueLostPct : valueLostPct // ignore: cast_nullable_to_non_nullable
as double,transportCostPkr: null == transportCostPkr ? _self.transportCostPkr : transportCostPkr // ignore: cast_nullable_to_non_nullable
as double,bestFor: null == bestFor ? _self.bestFor : bestFor // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of RouteInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteGeometryCopyWith<$Res> get geometry {
  
  return $RouteGeometryCopyWith<$Res>(_self.geometry, (value) {
    return _then(_self.copyWith(geometry: value));
  });
}
}


/// Adds pattern-matching-related methods to [RouteInfo].
extension RouteInfoPatterns on RouteInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteInfo value)  $default,){
final _that = this;
switch (_that) {
case _RouteInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteInfo value)?  $default,){
final _that = this;
switch (_that) {
case _RouteInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RouteGeometry geometry,  double distanceKm,  double durationH,  String eta,  double avgRoughness,  double valueLostPct,  double transportCostPkr,  List<String> bestFor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteInfo() when $default != null:
return $default(_that.geometry,_that.distanceKm,_that.durationH,_that.eta,_that.avgRoughness,_that.valueLostPct,_that.transportCostPkr,_that.bestFor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RouteGeometry geometry,  double distanceKm,  double durationH,  String eta,  double avgRoughness,  double valueLostPct,  double transportCostPkr,  List<String> bestFor)  $default,) {final _that = this;
switch (_that) {
case _RouteInfo():
return $default(_that.geometry,_that.distanceKm,_that.durationH,_that.eta,_that.avgRoughness,_that.valueLostPct,_that.transportCostPkr,_that.bestFor);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RouteGeometry geometry,  double distanceKm,  double durationH,  String eta,  double avgRoughness,  double valueLostPct,  double transportCostPkr,  List<String> bestFor)?  $default,) {final _that = this;
switch (_that) {
case _RouteInfo() when $default != null:
return $default(_that.geometry,_that.distanceKm,_that.durationH,_that.eta,_that.avgRoughness,_that.valueLostPct,_that.transportCostPkr,_that.bestFor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteInfo implements RouteInfo {
  const _RouteInfo({required this.geometry, required this.distanceKm, required this.durationH, required this.eta, required this.avgRoughness, required this.valueLostPct, required this.transportCostPkr,  List<String> bestFor = const <String>[]}): _bestFor = bestFor;
  factory _RouteInfo.fromJson(Map<String, dynamic> json) => _$RouteInfoFromJson(json);

@override final  RouteGeometry geometry;
@override final  double distanceKm;
@override final  double durationH;
@override final  String eta;
@override final  double avgRoughness;
@override final  double valueLostPct;
@override final  double transportCostPkr;
 final  List<String> _bestFor;
@override@JsonKey() List<String> get bestFor {
  if (_bestFor is EqualUnmodifiableListView) return _bestFor;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bestFor);
}


/// Create a copy of RouteInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteInfoCopyWith<_RouteInfo> get copyWith => __$RouteInfoCopyWithImpl<_RouteInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteInfo&&(identical(other.geometry, geometry) || other.geometry == geometry)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&(identical(other.durationH, durationH) || other.durationH == durationH)&&(identical(other.eta, eta) || other.eta == eta)&&(identical(other.avgRoughness, avgRoughness) || other.avgRoughness == avgRoughness)&&(identical(other.valueLostPct, valueLostPct) || other.valueLostPct == valueLostPct)&&(identical(other.transportCostPkr, transportCostPkr) || other.transportCostPkr == transportCostPkr)&&const DeepCollectionEquality().equals(other.bestFor, _bestFor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,geometry,distanceKm,durationH,eta,avgRoughness,valueLostPct,transportCostPkr,const DeepCollectionEquality().hash(_bestFor));
}

@override
String toString() {
    return 'RouteInfo(geometry: $geometry, distanceKm: $distanceKm, durationH: $durationH, eta: $eta, avgRoughness: $avgRoughness, valueLostPct: $valueLostPct, transportCostPkr: $transportCostPkr, bestFor: $bestFor)';
}


}

/// @nodoc
abstract mixin class _$RouteInfoCopyWith<$Res> implements $RouteInfoCopyWith<$Res> {
  factory _$RouteInfoCopyWith(_RouteInfo value, $Res Function(_RouteInfo) _then) = __$RouteInfoCopyWithImpl;
@override @useResult
$Res call({
 RouteGeometry geometry, double distanceKm, double durationH, String eta, double avgRoughness, double valueLostPct, double transportCostPkr, List<String> bestFor
});


@override $RouteGeometryCopyWith<$Res> get geometry;

}
/// @nodoc
class __$RouteInfoCopyWithImpl<$Res>
    implements _$RouteInfoCopyWith<$Res> {
  __$RouteInfoCopyWithImpl(this._self, this._then);

  final _RouteInfo _self;
  final $Res Function(_RouteInfo) _then;

/// Create a copy of RouteInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? geometry = null,Object? distanceKm = null,Object? durationH = null,Object? eta = null,Object? avgRoughness = null,Object? valueLostPct = null,Object? transportCostPkr = null,Object? bestFor = null,}) {
  return _then(_RouteInfo(
geometry: null == geometry ? _self.geometry : geometry // ignore: cast_nullable_to_non_nullable
as RouteGeometry,distanceKm: null == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double,durationH: null == durationH ? _self.durationH : durationH // ignore: cast_nullable_to_non_nullable
as double,eta: null == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as String,avgRoughness: null == avgRoughness ? _self.avgRoughness : avgRoughness // ignore: cast_nullable_to_non_nullable
as double,valueLostPct: null == valueLostPct ? _self.valueLostPct : valueLostPct // ignore: cast_nullable_to_non_nullable
as double,transportCostPkr: null == transportCostPkr ? _self.transportCostPkr : transportCostPkr // ignore: cast_nullable_to_non_nullable
as double,bestFor: null == bestFor ? _self._bestFor : bestFor // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of RouteInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteGeometryCopyWith<$Res> get geometry {
  
  return $RouteGeometryCopyWith<$Res>(_self.geometry, (value) {
    return _then(_self.copyWith(geometry: value));
  });
}
}


/// @nodoc
mixin _$RouteResult {

 String get algorithm; List<RouteInfo> get routes;
/// Create a copy of RouteResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteResultCopyWith<RouteResult> get copyWith => _$RouteResultCopyWithImpl<RouteResult>(this as RouteResult, _$identity);

  /// Serializes this RouteResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteResult&&(identical(other.algorithm, _this.algorithm) || other.algorithm == _this.algorithm)&&const DeepCollectionEquality().equals(other.routes, _this.routes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteResult;
  return Object.hash(runtimeType,_this.algorithm,const DeepCollectionEquality().hash(_this.routes));
}

@override
String toString() {
  final _this = this as RouteResult;
  return 'RouteResult(algorithm: ${_this.algorithm}, routes: ${_this.routes})';
}


}

/// @nodoc
abstract mixin class $RouteResultCopyWith<$Res>  {
  factory $RouteResultCopyWith(RouteResult value, $Res Function(RouteResult) _then) = _$RouteResultCopyWithImpl;
@useResult
$Res call({
 String algorithm, List<RouteInfo> routes
});




}
/// @nodoc
class _$RouteResultCopyWithImpl<$Res>
    implements $RouteResultCopyWith<$Res> {
  _$RouteResultCopyWithImpl(this._self, this._then);

  final RouteResult _self;
  final $Res Function(RouteResult) _then;

/// Create a copy of RouteResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? algorithm = null,Object? routes = null,}) {
  return _then(RouteResult(
algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as String,routes: null == routes ? _self.routes : routes // ignore: cast_nullable_to_non_nullable
as List<RouteInfo>,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteResult].
extension RouteResultPatterns on RouteResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteResult value)  $default,){
final _that = this;
switch (_that) {
case _RouteResult():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteResult value)?  $default,){
final _that = this;
switch (_that) {
case _RouteResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String algorithm,  List<RouteInfo> routes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteResult() when $default != null:
return $default(_that.algorithm,_that.routes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String algorithm,  List<RouteInfo> routes)  $default,) {final _that = this;
switch (_that) {
case _RouteResult():
return $default(_that.algorithm,_that.routes);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String algorithm,  List<RouteInfo> routes)?  $default,) {final _that = this;
switch (_that) {
case _RouteResult() when $default != null:
return $default(_that.algorithm,_that.routes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteResult implements RouteResult {
  const _RouteResult({required this.algorithm, required  List<RouteInfo> routes}): _routes = routes;
  factory _RouteResult.fromJson(Map<String, dynamic> json) => _$RouteResultFromJson(json);

@override final  String algorithm;
 final  List<RouteInfo> _routes;
@override List<RouteInfo> get routes {
  if (_routes is EqualUnmodifiableListView) return _routes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_routes);
}


/// Create a copy of RouteResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteResultCopyWith<_RouteResult> get copyWith => __$RouteResultCopyWithImpl<_RouteResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteResult&&(identical(other.algorithm, algorithm) || other.algorithm == algorithm)&&const DeepCollectionEquality().equals(other.routes, _routes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,algorithm,const DeepCollectionEquality().hash(_routes));
}

@override
String toString() {
    return 'RouteResult(algorithm: $algorithm, routes: $routes)';
}


}

/// @nodoc
abstract mixin class _$RouteResultCopyWith<$Res> implements $RouteResultCopyWith<$Res> {
  factory _$RouteResultCopyWith(_RouteResult value, $Res Function(_RouteResult) _then) = __$RouteResultCopyWithImpl;
@override @useResult
$Res call({
 String algorithm, List<RouteInfo> routes
});




}
/// @nodoc
class __$RouteResultCopyWithImpl<$Res>
    implements _$RouteResultCopyWith<$Res> {
  __$RouteResultCopyWithImpl(this._self, this._then);

  final _RouteResult _self;
  final $Res Function(_RouteResult) _then;

/// Create a copy of RouteResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? algorithm = null,Object? routes = null,}) {
  return _then(_RouteResult(
algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as String,routes: null == routes ? _self._routes : routes // ignore: cast_nullable_to_non_nullable
as List<RouteInfo>,
  ));
}


}


/// @nodoc
mixin _$MandiOption {

 String get mandi; String get district; double get lat; double get lon;@JsonKey(name: 'price_pkr_per_40kg') double get pricePkrPer40kg; String get priceDate; double get grossValuePkr; double get spoilageLossPkr; double get transportCostPkr; double get netRevenuePkr; RouteInfo get route;
/// Create a copy of MandiOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MandiOptionCopyWith<MandiOption> get copyWith => _$MandiOptionCopyWithImpl<MandiOption>(this as MandiOption, _$identity);

  /// Serializes this MandiOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MandiOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MandiOption&&(identical(other.mandi, _this.mandi) || other.mandi == _this.mandi)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&(identical(other.pricePkrPer40kg, _this.pricePkrPer40kg) || other.pricePkrPer40kg == _this.pricePkrPer40kg)&&(identical(other.priceDate, _this.priceDate) || other.priceDate == _this.priceDate)&&(identical(other.grossValuePkr, _this.grossValuePkr) || other.grossValuePkr == _this.grossValuePkr)&&(identical(other.spoilageLossPkr, _this.spoilageLossPkr) || other.spoilageLossPkr == _this.spoilageLossPkr)&&(identical(other.transportCostPkr, _this.transportCostPkr) || other.transportCostPkr == _this.transportCostPkr)&&(identical(other.netRevenuePkr, _this.netRevenuePkr) || other.netRevenuePkr == _this.netRevenuePkr)&&(identical(other.route, _this.route) || other.route == _this.route));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MandiOption;
  return Object.hash(runtimeType,_this.mandi,_this.district,_this.lat,_this.lon,_this.pricePkrPer40kg,_this.priceDate,_this.grossValuePkr,_this.spoilageLossPkr,_this.transportCostPkr,_this.netRevenuePkr,_this.route);
}

@override
String toString() {
  final _this = this as MandiOption;
  return 'MandiOption(mandi: ${_this.mandi}, district: ${_this.district}, lat: ${_this.lat}, lon: ${_this.lon}, pricePkrPer40kg: ${_this.pricePkrPer40kg}, priceDate: ${_this.priceDate}, grossValuePkr: ${_this.grossValuePkr}, spoilageLossPkr: ${_this.spoilageLossPkr}, transportCostPkr: ${_this.transportCostPkr}, netRevenuePkr: ${_this.netRevenuePkr}, route: ${_this.route})';
}


}

/// @nodoc
abstract mixin class $MandiOptionCopyWith<$Res>  {
  factory $MandiOptionCopyWith(MandiOption value, $Res Function(MandiOption) _then) = _$MandiOptionCopyWithImpl;
@useResult
$Res call({
 String mandi, String district, double lat, double lon,@JsonKey(name: 'price_pkr_per_40kg') double pricePkrPer40kg, String priceDate, double grossValuePkr, double spoilageLossPkr, double transportCostPkr, double netRevenuePkr, RouteInfo route
});


$RouteInfoCopyWith<$Res> get route;

}
/// @nodoc
class _$MandiOptionCopyWithImpl<$Res>
    implements $MandiOptionCopyWith<$Res> {
  _$MandiOptionCopyWithImpl(this._self, this._then);

  final MandiOption _self;
  final $Res Function(MandiOption) _then;

/// Create a copy of MandiOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mandi = null,Object? district = null,Object? lat = null,Object? lon = null,Object? pricePkrPer40kg = null,Object? priceDate = null,Object? grossValuePkr = null,Object? spoilageLossPkr = null,Object? transportCostPkr = null,Object? netRevenuePkr = null,Object? route = null,}) {
  return _then(MandiOption(
mandi: null == mandi ? _self.mandi : mandi // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,pricePkrPer40kg: null == pricePkrPer40kg ? _self.pricePkrPer40kg : pricePkrPer40kg // ignore: cast_nullable_to_non_nullable
as double,priceDate: null == priceDate ? _self.priceDate : priceDate // ignore: cast_nullable_to_non_nullable
as String,grossValuePkr: null == grossValuePkr ? _self.grossValuePkr : grossValuePkr // ignore: cast_nullable_to_non_nullable
as double,spoilageLossPkr: null == spoilageLossPkr ? _self.spoilageLossPkr : spoilageLossPkr // ignore: cast_nullable_to_non_nullable
as double,transportCostPkr: null == transportCostPkr ? _self.transportCostPkr : transportCostPkr // ignore: cast_nullable_to_non_nullable
as double,netRevenuePkr: null == netRevenuePkr ? _self.netRevenuePkr : netRevenuePkr // ignore: cast_nullable_to_non_nullable
as double,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as RouteInfo,
  ));
}
/// Create a copy of MandiOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteInfoCopyWith<$Res> get route {
  
  return $RouteInfoCopyWith<$Res>(_self.route, (value) {
    return _then(_self.copyWith(route: value));
  });
}
}


/// Adds pattern-matching-related methods to [MandiOption].
extension MandiOptionPatterns on MandiOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MandiOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MandiOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MandiOption value)  $default,){
final _that = this;
switch (_that) {
case _MandiOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MandiOption value)?  $default,){
final _that = this;
switch (_that) {
case _MandiOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mandi,  String district,  double lat,  double lon, @JsonKey(name: 'price_pkr_per_40kg')  double pricePkrPer40kg,  String priceDate,  double grossValuePkr,  double spoilageLossPkr,  double transportCostPkr,  double netRevenuePkr,  RouteInfo route)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MandiOption() when $default != null:
return $default(_that.mandi,_that.district,_that.lat,_that.lon,_that.pricePkrPer40kg,_that.priceDate,_that.grossValuePkr,_that.spoilageLossPkr,_that.transportCostPkr,_that.netRevenuePkr,_that.route);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mandi,  String district,  double lat,  double lon, @JsonKey(name: 'price_pkr_per_40kg')  double pricePkrPer40kg,  String priceDate,  double grossValuePkr,  double spoilageLossPkr,  double transportCostPkr,  double netRevenuePkr,  RouteInfo route)  $default,) {final _that = this;
switch (_that) {
case _MandiOption():
return $default(_that.mandi,_that.district,_that.lat,_that.lon,_that.pricePkrPer40kg,_that.priceDate,_that.grossValuePkr,_that.spoilageLossPkr,_that.transportCostPkr,_that.netRevenuePkr,_that.route);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mandi,  String district,  double lat,  double lon, @JsonKey(name: 'price_pkr_per_40kg')  double pricePkrPer40kg,  String priceDate,  double grossValuePkr,  double spoilageLossPkr,  double transportCostPkr,  double netRevenuePkr,  RouteInfo route)?  $default,) {final _that = this;
switch (_that) {
case _MandiOption() when $default != null:
return $default(_that.mandi,_that.district,_that.lat,_that.lon,_that.pricePkrPer40kg,_that.priceDate,_that.grossValuePkr,_that.spoilageLossPkr,_that.transportCostPkr,_that.netRevenuePkr,_that.route);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MandiOption implements MandiOption {
  const _MandiOption({required this.mandi, required this.district, required this.lat, required this.lon, @JsonKey(name: 'price_pkr_per_40kg') required this.pricePkrPer40kg, required this.priceDate, required this.grossValuePkr, required this.spoilageLossPkr, required this.transportCostPkr, required this.netRevenuePkr, required this.route});
  factory _MandiOption.fromJson(Map<String, dynamic> json) => _$MandiOptionFromJson(json);

@override final  String mandi;
@override final  String district;
@override final  double lat;
@override final  double lon;
@override@JsonKey(name: 'price_pkr_per_40kg') final  double pricePkrPer40kg;
@override final  String priceDate;
@override final  double grossValuePkr;
@override final  double spoilageLossPkr;
@override final  double transportCostPkr;
@override final  double netRevenuePkr;
@override final  RouteInfo route;

/// Create a copy of MandiOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MandiOptionCopyWith<_MandiOption> get copyWith => __$MandiOptionCopyWithImpl<_MandiOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MandiOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MandiOption&&(identical(other.mandi, mandi) || other.mandi == mandi)&&(identical(other.district, district) || other.district == district)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&(identical(other.pricePkrPer40kg, pricePkrPer40kg) || other.pricePkrPer40kg == pricePkrPer40kg)&&(identical(other.priceDate, priceDate) || other.priceDate == priceDate)&&(identical(other.grossValuePkr, grossValuePkr) || other.grossValuePkr == grossValuePkr)&&(identical(other.spoilageLossPkr, spoilageLossPkr) || other.spoilageLossPkr == spoilageLossPkr)&&(identical(other.transportCostPkr, transportCostPkr) || other.transportCostPkr == transportCostPkr)&&(identical(other.netRevenuePkr, netRevenuePkr) || other.netRevenuePkr == netRevenuePkr)&&(identical(other.route, route) || other.route == route));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mandi,district,lat,lon,pricePkrPer40kg,priceDate,grossValuePkr,spoilageLossPkr,transportCostPkr,netRevenuePkr,route);
}

@override
String toString() {
    return 'MandiOption(mandi: $mandi, district: $district, lat: $lat, lon: $lon, pricePkrPer40kg: $pricePkrPer40kg, priceDate: $priceDate, grossValuePkr: $grossValuePkr, spoilageLossPkr: $spoilageLossPkr, transportCostPkr: $transportCostPkr, netRevenuePkr: $netRevenuePkr, route: $route)';
}


}

/// @nodoc
abstract mixin class _$MandiOptionCopyWith<$Res> implements $MandiOptionCopyWith<$Res> {
  factory _$MandiOptionCopyWith(_MandiOption value, $Res Function(_MandiOption) _then) = __$MandiOptionCopyWithImpl;
@override @useResult
$Res call({
 String mandi, String district, double lat, double lon,@JsonKey(name: 'price_pkr_per_40kg') double pricePkrPer40kg, String priceDate, double grossValuePkr, double spoilageLossPkr, double transportCostPkr, double netRevenuePkr, RouteInfo route
});


@override $RouteInfoCopyWith<$Res> get route;

}
/// @nodoc
class __$MandiOptionCopyWithImpl<$Res>
    implements _$MandiOptionCopyWith<$Res> {
  __$MandiOptionCopyWithImpl(this._self, this._then);

  final _MandiOption _self;
  final $Res Function(_MandiOption) _then;

/// Create a copy of MandiOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mandi = null,Object? district = null,Object? lat = null,Object? lon = null,Object? pricePkrPer40kg = null,Object? priceDate = null,Object? grossValuePkr = null,Object? spoilageLossPkr = null,Object? transportCostPkr = null,Object? netRevenuePkr = null,Object? route = null,}) {
  return _then(_MandiOption(
mandi: null == mandi ? _self.mandi : mandi // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,pricePkrPer40kg: null == pricePkrPer40kg ? _self.pricePkrPer40kg : pricePkrPer40kg // ignore: cast_nullable_to_non_nullable
as double,priceDate: null == priceDate ? _self.priceDate : priceDate // ignore: cast_nullable_to_non_nullable
as String,grossValuePkr: null == grossValuePkr ? _self.grossValuePkr : grossValuePkr // ignore: cast_nullable_to_non_nullable
as double,spoilageLossPkr: null == spoilageLossPkr ? _self.spoilageLossPkr : spoilageLossPkr // ignore: cast_nullable_to_non_nullable
as double,transportCostPkr: null == transportCostPkr ? _self.transportCostPkr : transportCostPkr // ignore: cast_nullable_to_non_nullable
as double,netRevenuePkr: null == netRevenuePkr ? _self.netRevenuePkr : netRevenuePkr // ignore: cast_nullable_to_non_nullable
as double,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as RouteInfo,
  ));
}

/// Create a copy of MandiOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteInfoCopyWith<$Res> get route {
  
  return $RouteInfoCopyWith<$Res>(_self.route, (value) {
    return _then(_self.copyWith(route: value));
  });
}
}


/// @nodoc
mixin _$Recommendation {

 String get crop; double get quantityKg; double get temperatureC; List<MandiOption> get recommendations; List<String> get assumptions;
/// Create a copy of Recommendation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecommendationCopyWith<Recommendation> get copyWith => _$RecommendationCopyWithImpl<Recommendation>(this as Recommendation, _$identity);

  /// Serializes this Recommendation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Recommendation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Recommendation&&(identical(other.crop, _this.crop) || other.crop == _this.crop)&&(identical(other.quantityKg, _this.quantityKg) || other.quantityKg == _this.quantityKg)&&(identical(other.temperatureC, _this.temperatureC) || other.temperatureC == _this.temperatureC)&&const DeepCollectionEquality().equals(other.recommendations, _this.recommendations)&&const DeepCollectionEquality().equals(other.assumptions, _this.assumptions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Recommendation;
  return Object.hash(runtimeType,_this.crop,_this.quantityKg,_this.temperatureC,const DeepCollectionEquality().hash(_this.recommendations),const DeepCollectionEquality().hash(_this.assumptions));
}

@override
String toString() {
  final _this = this as Recommendation;
  return 'Recommendation(crop: ${_this.crop}, quantityKg: ${_this.quantityKg}, temperatureC: ${_this.temperatureC}, recommendations: ${_this.recommendations}, assumptions: ${_this.assumptions})';
}


}

/// @nodoc
abstract mixin class $RecommendationCopyWith<$Res>  {
  factory $RecommendationCopyWith(Recommendation value, $Res Function(Recommendation) _then) = _$RecommendationCopyWithImpl;
@useResult
$Res call({
 String crop, double quantityKg, double temperatureC, List<MandiOption> recommendations, List<String> assumptions
});




}
/// @nodoc
class _$RecommendationCopyWithImpl<$Res>
    implements $RecommendationCopyWith<$Res> {
  _$RecommendationCopyWithImpl(this._self, this._then);

  final Recommendation _self;
  final $Res Function(Recommendation) _then;

/// Create a copy of Recommendation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crop = null,Object? quantityKg = null,Object? temperatureC = null,Object? recommendations = null,Object? assumptions = null,}) {
  return _then(Recommendation(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,quantityKg: null == quantityKg ? _self.quantityKg : quantityKg // ignore: cast_nullable_to_non_nullable
as double,temperatureC: null == temperatureC ? _self.temperatureC : temperatureC // ignore: cast_nullable_to_non_nullable
as double,recommendations: null == recommendations ? _self.recommendations : recommendations // ignore: cast_nullable_to_non_nullable
as List<MandiOption>,assumptions: null == assumptions ? _self.assumptions : assumptions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Recommendation].
extension RecommendationPatterns on Recommendation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Recommendation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Recommendation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Recommendation value)  $default,){
final _that = this;
switch (_that) {
case _Recommendation():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Recommendation value)?  $default,){
final _that = this;
switch (_that) {
case _Recommendation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String crop,  double quantityKg,  double temperatureC,  List<MandiOption> recommendations,  List<String> assumptions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Recommendation() when $default != null:
return $default(_that.crop,_that.quantityKg,_that.temperatureC,_that.recommendations,_that.assumptions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String crop,  double quantityKg,  double temperatureC,  List<MandiOption> recommendations,  List<String> assumptions)  $default,) {final _that = this;
switch (_that) {
case _Recommendation():
return $default(_that.crop,_that.quantityKg,_that.temperatureC,_that.recommendations,_that.assumptions);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String crop,  double quantityKg,  double temperatureC,  List<MandiOption> recommendations,  List<String> assumptions)?  $default,) {final _that = this;
switch (_that) {
case _Recommendation() when $default != null:
return $default(_that.crop,_that.quantityKg,_that.temperatureC,_that.recommendations,_that.assumptions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Recommendation implements Recommendation {
  const _Recommendation({required this.crop, required this.quantityKg, required this.temperatureC, required  List<MandiOption> recommendations,  List<String> assumptions = const <String>[]}): _recommendations = recommendations,_assumptions = assumptions;
  factory _Recommendation.fromJson(Map<String, dynamic> json) => _$RecommendationFromJson(json);

@override final  String crop;
@override final  double quantityKg;
@override final  double temperatureC;
 final  List<MandiOption> _recommendations;
@override List<MandiOption> get recommendations {
  if (_recommendations is EqualUnmodifiableListView) return _recommendations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recommendations);
}

 final  List<String> _assumptions;
@override@JsonKey() List<String> get assumptions {
  if (_assumptions is EqualUnmodifiableListView) return _assumptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_assumptions);
}


/// Create a copy of Recommendation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecommendationCopyWith<_Recommendation> get copyWith => __$RecommendationCopyWithImpl<_Recommendation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecommendationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Recommendation&&(identical(other.crop, crop) || other.crop == crop)&&(identical(other.quantityKg, quantityKg) || other.quantityKg == quantityKg)&&(identical(other.temperatureC, temperatureC) || other.temperatureC == temperatureC)&&const DeepCollectionEquality().equals(other.recommendations, _recommendations)&&const DeepCollectionEquality().equals(other.assumptions, _assumptions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,crop,quantityKg,temperatureC,const DeepCollectionEquality().hash(_recommendations),const DeepCollectionEquality().hash(_assumptions));
}

@override
String toString() {
    return 'Recommendation(crop: $crop, quantityKg: $quantityKg, temperatureC: $temperatureC, recommendations: $recommendations, assumptions: $assumptions)';
}


}

/// @nodoc
abstract mixin class _$RecommendationCopyWith<$Res> implements $RecommendationCopyWith<$Res> {
  factory _$RecommendationCopyWith(_Recommendation value, $Res Function(_Recommendation) _then) = __$RecommendationCopyWithImpl;
@override @useResult
$Res call({
 String crop, double quantityKg, double temperatureC, List<MandiOption> recommendations, List<String> assumptions
});




}
/// @nodoc
class __$RecommendationCopyWithImpl<$Res>
    implements _$RecommendationCopyWith<$Res> {
  __$RecommendationCopyWithImpl(this._self, this._then);

  final _Recommendation _self;
  final $Res Function(_Recommendation) _then;

/// Create a copy of Recommendation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crop = null,Object? quantityKg = null,Object? temperatureC = null,Object? recommendations = null,Object? assumptions = null,}) {
  return _then(_Recommendation(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,quantityKg: null == quantityKg ? _self.quantityKg : quantityKg // ignore: cast_nullable_to_non_nullable
as double,temperatureC: null == temperatureC ? _self.temperatureC : temperatureC // ignore: cast_nullable_to_non_nullable
as double,recommendations: null == recommendations ? _self._recommendations : recommendations // ignore: cast_nullable_to_non_nullable
as List<MandiOption>,assumptions: null == assumptions ? _self._assumptions : assumptions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$RouteWeights {

 double get alpha; double get beta; double get gamma; double get delta;
/// Create a copy of RouteWeights
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteWeightsCopyWith<RouteWeights> get copyWith => _$RouteWeightsCopyWithImpl<RouteWeights>(this as RouteWeights, _$identity);

  /// Serializes this RouteWeights to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteWeights;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteWeights&&(identical(other.alpha, _this.alpha) || other.alpha == _this.alpha)&&(identical(other.beta, _this.beta) || other.beta == _this.beta)&&(identical(other.gamma, _this.gamma) || other.gamma == _this.gamma)&&(identical(other.delta, _this.delta) || other.delta == _this.delta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteWeights;
  return Object.hash(runtimeType,_this.alpha,_this.beta,_this.gamma,_this.delta);
}

@override
String toString() {
  final _this = this as RouteWeights;
  return 'RouteWeights(alpha: ${_this.alpha}, beta: ${_this.beta}, gamma: ${_this.gamma}, delta: ${_this.delta})';
}


}

/// @nodoc
abstract mixin class $RouteWeightsCopyWith<$Res>  {
  factory $RouteWeightsCopyWith(RouteWeights value, $Res Function(RouteWeights) _then) = _$RouteWeightsCopyWithImpl;
@useResult
$Res call({
 double alpha, double beta, double gamma, double delta
});




}
/// @nodoc
class _$RouteWeightsCopyWithImpl<$Res>
    implements $RouteWeightsCopyWith<$Res> {
  _$RouteWeightsCopyWithImpl(this._self, this._then);

  final RouteWeights _self;
  final $Res Function(RouteWeights) _then;

/// Create a copy of RouteWeights
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? alpha = null,Object? beta = null,Object? gamma = null,Object? delta = null,}) {
  return _then(RouteWeights(
alpha: null == alpha ? _self.alpha : alpha // ignore: cast_nullable_to_non_nullable
as double,beta: null == beta ? _self.beta : beta // ignore: cast_nullable_to_non_nullable
as double,gamma: null == gamma ? _self.gamma : gamma // ignore: cast_nullable_to_non_nullable
as double,delta: null == delta ? _self.delta : delta // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteWeights].
extension RouteWeightsPatterns on RouteWeights {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteWeights value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteWeights() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteWeights value)  $default,){
final _that = this;
switch (_that) {
case _RouteWeights():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteWeights value)?  $default,){
final _that = this;
switch (_that) {
case _RouteWeights() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double alpha,  double beta,  double gamma,  double delta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteWeights() when $default != null:
return $default(_that.alpha,_that.beta,_that.gamma,_that.delta);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double alpha,  double beta,  double gamma,  double delta)  $default,) {final _that = this;
switch (_that) {
case _RouteWeights():
return $default(_that.alpha,_that.beta,_that.gamma,_that.delta);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double alpha,  double beta,  double gamma,  double delta)?  $default,) {final _that = this;
switch (_that) {
case _RouteWeights() when $default != null:
return $default(_that.alpha,_that.beta,_that.gamma,_that.delta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteWeights implements RouteWeights {
  const _RouteWeights({required this.alpha, required this.beta, required this.gamma, required this.delta});
  factory _RouteWeights.fromJson(Map<String, dynamic> json) => _$RouteWeightsFromJson(json);

@override final  double alpha;
@override final  double beta;
@override final  double gamma;
@override final  double delta;

/// Create a copy of RouteWeights
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteWeightsCopyWith<_RouteWeights> get copyWith => __$RouteWeightsCopyWithImpl<_RouteWeights>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteWeightsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteWeights&&(identical(other.alpha, alpha) || other.alpha == alpha)&&(identical(other.beta, beta) || other.beta == beta)&&(identical(other.gamma, gamma) || other.gamma == gamma)&&(identical(other.delta, delta) || other.delta == delta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,alpha,beta,gamma,delta);
}

@override
String toString() {
    return 'RouteWeights(alpha: $alpha, beta: $beta, gamma: $gamma, delta: $delta)';
}


}

/// @nodoc
abstract mixin class _$RouteWeightsCopyWith<$Res> implements $RouteWeightsCopyWith<$Res> {
  factory _$RouteWeightsCopyWith(_RouteWeights value, $Res Function(_RouteWeights) _then) = __$RouteWeightsCopyWithImpl;
@override @useResult
$Res call({
 double alpha, double beta, double gamma, double delta
});




}
/// @nodoc
class __$RouteWeightsCopyWithImpl<$Res>
    implements _$RouteWeightsCopyWith<$Res> {
  __$RouteWeightsCopyWithImpl(this._self, this._then);

  final _RouteWeights _self;
  final $Res Function(_RouteWeights) _then;

/// Create a copy of RouteWeights
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? alpha = null,Object? beta = null,Object? gamma = null,Object? delta = null,}) {
  return _then(_RouteWeights(
alpha: null == alpha ? _self.alpha : alpha // ignore: cast_nullable_to_non_nullable
as double,beta: null == beta ? _self.beta : beta // ignore: cast_nullable_to_non_nullable
as double,gamma: null == gamma ? _self.gamma : gamma // ignore: cast_nullable_to_non_nullable
as double,delta: null == delta ? _self.delta : delta // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$PricePoint {

 DateTime get date;@JsonKey(name: 'price_pkr_per_40kg') double get pricePkrPer40kg;
/// Create a copy of PricePoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PricePointCopyWith<PricePoint> get copyWith => _$PricePointCopyWithImpl<PricePoint>(this as PricePoint, _$identity);

  /// Serializes this PricePoint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PricePoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PricePoint&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.pricePkrPer40kg, _this.pricePkrPer40kg) || other.pricePkrPer40kg == _this.pricePkrPer40kg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PricePoint;
  return Object.hash(runtimeType,_this.date,_this.pricePkrPer40kg);
}

@override
String toString() {
  final _this = this as PricePoint;
  return 'PricePoint(date: ${_this.date}, pricePkrPer40kg: ${_this.pricePkrPer40kg})';
}


}

/// @nodoc
abstract mixin class $PricePointCopyWith<$Res>  {
  factory $PricePointCopyWith(PricePoint value, $Res Function(PricePoint) _then) = _$PricePointCopyWithImpl;
@useResult
$Res call({
 DateTime date,@JsonKey(name: 'price_pkr_per_40kg') double pricePkrPer40kg
});




}
/// @nodoc
class _$PricePointCopyWithImpl<$Res>
    implements $PricePointCopyWith<$Res> {
  _$PricePointCopyWithImpl(this._self, this._then);

  final PricePoint _self;
  final $Res Function(PricePoint) _then;

/// Create a copy of PricePoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? pricePkrPer40kg = null,}) {
  return _then(PricePoint(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,pricePkrPer40kg: null == pricePkrPer40kg ? _self.pricePkrPer40kg : pricePkrPer40kg // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PricePoint].
extension PricePointPatterns on PricePoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PricePoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PricePoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PricePoint value)  $default,){
final _that = this;
switch (_that) {
case _PricePoint():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PricePoint value)?  $default,){
final _that = this;
switch (_that) {
case _PricePoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date, @JsonKey(name: 'price_pkr_per_40kg')  double pricePkrPer40kg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PricePoint() when $default != null:
return $default(_that.date,_that.pricePkrPer40kg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date, @JsonKey(name: 'price_pkr_per_40kg')  double pricePkrPer40kg)  $default,) {final _that = this;
switch (_that) {
case _PricePoint():
return $default(_that.date,_that.pricePkrPer40kg);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date, @JsonKey(name: 'price_pkr_per_40kg')  double pricePkrPer40kg)?  $default,) {final _that = this;
switch (_that) {
case _PricePoint() when $default != null:
return $default(_that.date,_that.pricePkrPer40kg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PricePoint implements PricePoint {
  const _PricePoint({required this.date, @JsonKey(name: 'price_pkr_per_40kg') required this.pricePkrPer40kg});
  factory _PricePoint.fromJson(Map<String, dynamic> json) => _$PricePointFromJson(json);

@override final  DateTime date;
@override@JsonKey(name: 'price_pkr_per_40kg') final  double pricePkrPer40kg;

/// Create a copy of PricePoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PricePointCopyWith<_PricePoint> get copyWith => __$PricePointCopyWithImpl<_PricePoint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PricePointToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PricePoint&&(identical(other.date, date) || other.date == date)&&(identical(other.pricePkrPer40kg, pricePkrPer40kg) || other.pricePkrPer40kg == pricePkrPer40kg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,pricePkrPer40kg);
}

@override
String toString() {
    return 'PricePoint(date: $date, pricePkrPer40kg: $pricePkrPer40kg)';
}


}

/// @nodoc
abstract mixin class _$PricePointCopyWith<$Res> implements $PricePointCopyWith<$Res> {
  factory _$PricePointCopyWith(_PricePoint value, $Res Function(_PricePoint) _then) = __$PricePointCopyWithImpl;
@override @useResult
$Res call({
 DateTime date,@JsonKey(name: 'price_pkr_per_40kg') double pricePkrPer40kg
});




}
/// @nodoc
class __$PricePointCopyWithImpl<$Res>
    implements _$PricePointCopyWith<$Res> {
  __$PricePointCopyWithImpl(this._self, this._then);

  final _PricePoint _self;
  final $Res Function(_PricePoint) _then;

/// Create a copy of PricePoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? pricePkrPer40kg = null,}) {
  return _then(_PricePoint(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,pricePkrPer40kg: null == pricePkrPer40kg ? _self.pricePkrPer40kg : pricePkrPer40kg // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$PriceSeries {

 String get mandi; String get district; List<PricePoint> get points;
/// Create a copy of PriceSeries
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriceSeriesCopyWith<PriceSeries> get copyWith => _$PriceSeriesCopyWithImpl<PriceSeries>(this as PriceSeries, _$identity);

  /// Serializes this PriceSeries to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PriceSeries;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceSeries&&(identical(other.mandi, _this.mandi) || other.mandi == _this.mandi)&&(identical(other.district, _this.district) || other.district == _this.district)&&const DeepCollectionEquality().equals(other.points, _this.points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PriceSeries;
  return Object.hash(runtimeType,_this.mandi,_this.district,const DeepCollectionEquality().hash(_this.points));
}

@override
String toString() {
  final _this = this as PriceSeries;
  return 'PriceSeries(mandi: ${_this.mandi}, district: ${_this.district}, points: ${_this.points})';
}


}

/// @nodoc
abstract mixin class $PriceSeriesCopyWith<$Res>  {
  factory $PriceSeriesCopyWith(PriceSeries value, $Res Function(PriceSeries) _then) = _$PriceSeriesCopyWithImpl;
@useResult
$Res call({
 String mandi, String district, List<PricePoint> points
});




}
/// @nodoc
class _$PriceSeriesCopyWithImpl<$Res>
    implements $PriceSeriesCopyWith<$Res> {
  _$PriceSeriesCopyWithImpl(this._self, this._then);

  final PriceSeries _self;
  final $Res Function(PriceSeries) _then;

/// Create a copy of PriceSeries
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mandi = null,Object? district = null,Object? points = null,}) {
  return _then(PriceSeries(
mandi: null == mandi ? _self.mandi : mandi // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<PricePoint>,
  ));
}

}


/// Adds pattern-matching-related methods to [PriceSeries].
extension PriceSeriesPatterns on PriceSeries {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PriceSeries value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PriceSeries() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PriceSeries value)  $default,){
final _that = this;
switch (_that) {
case _PriceSeries():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PriceSeries value)?  $default,){
final _that = this;
switch (_that) {
case _PriceSeries() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mandi,  String district,  List<PricePoint> points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PriceSeries() when $default != null:
return $default(_that.mandi,_that.district,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mandi,  String district,  List<PricePoint> points)  $default,) {final _that = this;
switch (_that) {
case _PriceSeries():
return $default(_that.mandi,_that.district,_that.points);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mandi,  String district,  List<PricePoint> points)?  $default,) {final _that = this;
switch (_that) {
case _PriceSeries() when $default != null:
return $default(_that.mandi,_that.district,_that.points);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PriceSeries implements PriceSeries {
  const _PriceSeries({required this.mandi, required this.district, required  List<PricePoint> points}): _points = points;
  factory _PriceSeries.fromJson(Map<String, dynamic> json) => _$PriceSeriesFromJson(json);

@override final  String mandi;
@override final  String district;
 final  List<PricePoint> _points;
@override List<PricePoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}


/// Create a copy of PriceSeries
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriceSeriesCopyWith<_PriceSeries> get copyWith => __$PriceSeriesCopyWithImpl<_PriceSeries>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PriceSeriesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceSeries&&(identical(other.mandi, mandi) || other.mandi == mandi)&&(identical(other.district, district) || other.district == district)&&const DeepCollectionEquality().equals(other.points, _points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mandi,district,const DeepCollectionEquality().hash(_points));
}

@override
String toString() {
    return 'PriceSeries(mandi: $mandi, district: $district, points: $points)';
}


}

/// @nodoc
abstract mixin class _$PriceSeriesCopyWith<$Res> implements $PriceSeriesCopyWith<$Res> {
  factory _$PriceSeriesCopyWith(_PriceSeries value, $Res Function(_PriceSeries) _then) = __$PriceSeriesCopyWithImpl;
@override @useResult
$Res call({
 String mandi, String district, List<PricePoint> points
});




}
/// @nodoc
class __$PriceSeriesCopyWithImpl<$Res>
    implements _$PriceSeriesCopyWith<$Res> {
  __$PriceSeriesCopyWithImpl(this._self, this._then);

  final _PriceSeries _self;
  final $Res Function(_PriceSeries) _then;

/// Create a copy of PriceSeries
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mandi = null,Object? district = null,Object? points = null,}) {
  return _then(_PriceSeries(
mandi: null == mandi ? _self.mandi : mandi // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<PricePoint>,
  ));
}


}


/// @nodoc
mixin _$LatestPrice {

 String get mandi; String get district; DateTime get date;@JsonKey(name: 'price_pkr_per_40kg') double get pricePkrPer40kg;
/// Create a copy of LatestPrice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LatestPriceCopyWith<LatestPrice> get copyWith => _$LatestPriceCopyWithImpl<LatestPrice>(this as LatestPrice, _$identity);

  /// Serializes this LatestPrice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LatestPrice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LatestPrice&&(identical(other.mandi, _this.mandi) || other.mandi == _this.mandi)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.pricePkrPer40kg, _this.pricePkrPer40kg) || other.pricePkrPer40kg == _this.pricePkrPer40kg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LatestPrice;
  return Object.hash(runtimeType,_this.mandi,_this.district,_this.date,_this.pricePkrPer40kg);
}

@override
String toString() {
  final _this = this as LatestPrice;
  return 'LatestPrice(mandi: ${_this.mandi}, district: ${_this.district}, date: ${_this.date}, pricePkrPer40kg: ${_this.pricePkrPer40kg})';
}


}

/// @nodoc
abstract mixin class $LatestPriceCopyWith<$Res>  {
  factory $LatestPriceCopyWith(LatestPrice value, $Res Function(LatestPrice) _then) = _$LatestPriceCopyWithImpl;
@useResult
$Res call({
 String mandi, String district, DateTime date,@JsonKey(name: 'price_pkr_per_40kg') double pricePkrPer40kg
});




}
/// @nodoc
class _$LatestPriceCopyWithImpl<$Res>
    implements $LatestPriceCopyWith<$Res> {
  _$LatestPriceCopyWithImpl(this._self, this._then);

  final LatestPrice _self;
  final $Res Function(LatestPrice) _then;

/// Create a copy of LatestPrice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mandi = null,Object? district = null,Object? date = null,Object? pricePkrPer40kg = null,}) {
  return _then(LatestPrice(
mandi: null == mandi ? _self.mandi : mandi // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,pricePkrPer40kg: null == pricePkrPer40kg ? _self.pricePkrPer40kg : pricePkrPer40kg // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [LatestPrice].
extension LatestPricePatterns on LatestPrice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LatestPrice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LatestPrice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LatestPrice value)  $default,){
final _that = this;
switch (_that) {
case _LatestPrice():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LatestPrice value)?  $default,){
final _that = this;
switch (_that) {
case _LatestPrice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mandi,  String district,  DateTime date, @JsonKey(name: 'price_pkr_per_40kg')  double pricePkrPer40kg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LatestPrice() when $default != null:
return $default(_that.mandi,_that.district,_that.date,_that.pricePkrPer40kg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mandi,  String district,  DateTime date, @JsonKey(name: 'price_pkr_per_40kg')  double pricePkrPer40kg)  $default,) {final _that = this;
switch (_that) {
case _LatestPrice():
return $default(_that.mandi,_that.district,_that.date,_that.pricePkrPer40kg);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mandi,  String district,  DateTime date, @JsonKey(name: 'price_pkr_per_40kg')  double pricePkrPer40kg)?  $default,) {final _that = this;
switch (_that) {
case _LatestPrice() when $default != null:
return $default(_that.mandi,_that.district,_that.date,_that.pricePkrPer40kg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LatestPrice implements LatestPrice {
  const _LatestPrice({required this.mandi, required this.district, required this.date, @JsonKey(name: 'price_pkr_per_40kg') required this.pricePkrPer40kg});
  factory _LatestPrice.fromJson(Map<String, dynamic> json) => _$LatestPriceFromJson(json);

@override final  String mandi;
@override final  String district;
@override final  DateTime date;
@override@JsonKey(name: 'price_pkr_per_40kg') final  double pricePkrPer40kg;

/// Create a copy of LatestPrice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LatestPriceCopyWith<_LatestPrice> get copyWith => __$LatestPriceCopyWithImpl<_LatestPrice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LatestPriceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LatestPrice&&(identical(other.mandi, mandi) || other.mandi == mandi)&&(identical(other.district, district) || other.district == district)&&(identical(other.date, date) || other.date == date)&&(identical(other.pricePkrPer40kg, pricePkrPer40kg) || other.pricePkrPer40kg == pricePkrPer40kg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mandi,district,date,pricePkrPer40kg);
}

@override
String toString() {
    return 'LatestPrice(mandi: $mandi, district: $district, date: $date, pricePkrPer40kg: $pricePkrPer40kg)';
}


}

/// @nodoc
abstract mixin class _$LatestPriceCopyWith<$Res> implements $LatestPriceCopyWith<$Res> {
  factory _$LatestPriceCopyWith(_LatestPrice value, $Res Function(_LatestPrice) _then) = __$LatestPriceCopyWithImpl;
@override @useResult
$Res call({
 String mandi, String district, DateTime date,@JsonKey(name: 'price_pkr_per_40kg') double pricePkrPer40kg
});




}
/// @nodoc
class __$LatestPriceCopyWithImpl<$Res>
    implements _$LatestPriceCopyWith<$Res> {
  __$LatestPriceCopyWithImpl(this._self, this._then);

  final _LatestPrice _self;
  final $Res Function(_LatestPrice) _then;

/// Create a copy of LatestPrice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mandi = null,Object? district = null,Object? date = null,Object? pricePkrPer40kg = null,}) {
  return _then(_LatestPrice(
mandi: null == mandi ? _self.mandi : mandi // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,pricePkrPer40kg: null == pricePkrPer40kg ? _self.pricePkrPer40kg : pricePkrPer40kg // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$MarketPrices {

 String get crop; List<PriceSeries> get series; List<LatestPrice> get latest;
/// Create a copy of MarketPrices
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarketPricesCopyWith<MarketPrices> get copyWith => _$MarketPricesCopyWithImpl<MarketPrices>(this as MarketPrices, _$identity);

  /// Serializes this MarketPrices to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MarketPrices;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarketPrices&&(identical(other.crop, _this.crop) || other.crop == _this.crop)&&const DeepCollectionEquality().equals(other.series, _this.series)&&const DeepCollectionEquality().equals(other.latest, _this.latest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MarketPrices;
  return Object.hash(runtimeType,_this.crop,const DeepCollectionEquality().hash(_this.series),const DeepCollectionEquality().hash(_this.latest));
}

@override
String toString() {
  final _this = this as MarketPrices;
  return 'MarketPrices(crop: ${_this.crop}, series: ${_this.series}, latest: ${_this.latest})';
}


}

/// @nodoc
abstract mixin class $MarketPricesCopyWith<$Res>  {
  factory $MarketPricesCopyWith(MarketPrices value, $Res Function(MarketPrices) _then) = _$MarketPricesCopyWithImpl;
@useResult
$Res call({
 String crop, List<PriceSeries> series, List<LatestPrice> latest
});




}
/// @nodoc
class _$MarketPricesCopyWithImpl<$Res>
    implements $MarketPricesCopyWith<$Res> {
  _$MarketPricesCopyWithImpl(this._self, this._then);

  final MarketPrices _self;
  final $Res Function(MarketPrices) _then;

/// Create a copy of MarketPrices
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? crop = null,Object? series = null,Object? latest = null,}) {
  return _then(MarketPrices(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,series: null == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as List<PriceSeries>,latest: null == latest ? _self.latest : latest // ignore: cast_nullable_to_non_nullable
as List<LatestPrice>,
  ));
}

}


/// Adds pattern-matching-related methods to [MarketPrices].
extension MarketPricesPatterns on MarketPrices {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MarketPrices value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MarketPrices() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MarketPrices value)  $default,){
final _that = this;
switch (_that) {
case _MarketPrices():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MarketPrices value)?  $default,){
final _that = this;
switch (_that) {
case _MarketPrices() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String crop,  List<PriceSeries> series,  List<LatestPrice> latest)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MarketPrices() when $default != null:
return $default(_that.crop,_that.series,_that.latest);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String crop,  List<PriceSeries> series,  List<LatestPrice> latest)  $default,) {final _that = this;
switch (_that) {
case _MarketPrices():
return $default(_that.crop,_that.series,_that.latest);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String crop,  List<PriceSeries> series,  List<LatestPrice> latest)?  $default,) {final _that = this;
switch (_that) {
case _MarketPrices() when $default != null:
return $default(_that.crop,_that.series,_that.latest);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MarketPrices implements MarketPrices {
  const _MarketPrices({required this.crop, required  List<PriceSeries> series, required  List<LatestPrice> latest}): _series = series,_latest = latest;
  factory _MarketPrices.fromJson(Map<String, dynamic> json) => _$MarketPricesFromJson(json);

@override final  String crop;
 final  List<PriceSeries> _series;
@override List<PriceSeries> get series {
  if (_series is EqualUnmodifiableListView) return _series;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_series);
}

 final  List<LatestPrice> _latest;
@override List<LatestPrice> get latest {
  if (_latest is EqualUnmodifiableListView) return _latest;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_latest);
}


/// Create a copy of MarketPrices
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarketPricesCopyWith<_MarketPrices> get copyWith => __$MarketPricesCopyWithImpl<_MarketPrices>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MarketPricesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarketPrices&&(identical(other.crop, crop) || other.crop == crop)&&const DeepCollectionEquality().equals(other.series, _series)&&const DeepCollectionEquality().equals(other.latest, _latest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,crop,const DeepCollectionEquality().hash(_series),const DeepCollectionEquality().hash(_latest));
}

@override
String toString() {
    return 'MarketPrices(crop: $crop, series: $series, latest: $latest)';
}


}

/// @nodoc
abstract mixin class _$MarketPricesCopyWith<$Res> implements $MarketPricesCopyWith<$Res> {
  factory _$MarketPricesCopyWith(_MarketPrices value, $Res Function(_MarketPrices) _then) = __$MarketPricesCopyWithImpl;
@override @useResult
$Res call({
 String crop, List<PriceSeries> series, List<LatestPrice> latest
});




}
/// @nodoc
class __$MarketPricesCopyWithImpl<$Res>
    implements _$MarketPricesCopyWith<$Res> {
  __$MarketPricesCopyWithImpl(this._self, this._then);

  final _MarketPrices _self;
  final $Res Function(_MarketPrices) _then;

/// Create a copy of MarketPrices
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? crop = null,Object? series = null,Object? latest = null,}) {
  return _then(_MarketPrices(
crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as String,series: null == series ? _self._series : series // ignore: cast_nullable_to_non_nullable
as List<PriceSeries>,latest: null == latest ? _self._latest : latest // ignore: cast_nullable_to_non_nullable
as List<LatestPrice>,
  ));
}


}

// dart format on
