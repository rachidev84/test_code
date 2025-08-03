// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_collection.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetChannelCollectionCollection on Isar {
  IsarCollection<ChannelCollection> get channelCollections => this.collection();
}

const ChannelCollectionSchema = CollectionSchema(
  name: r'ChannelCollection',
  id: 9168784464248171460,
  properties: {
    r'addedAt': PropertySchema(
      id: 0,
      name: r'addedAt',
      type: IsarType.dateTime,
    ),
    r'catchupDays': PropertySchema(
      id: 1,
      name: r'catchupDays',
      type: IsarType.long,
    ),
    r'catchupSource': PropertySchema(
      id: 2,
      name: r'catchupSource',
      type: IsarType.string,
    ),
    r'customOrder': PropertySchema(
      id: 3,
      name: r'customOrder',
      type: IsarType.long,
    ),
    r'groupTitle': PropertySchema(
      id: 4,
      name: r'groupTitle',
      type: IsarType.string,
    ),
    r'hasCatchup': PropertySchema(
      id: 5,
      name: r'hasCatchup',
      type: IsarType.bool,
    ),
    r'hasEpg': PropertySchema(
      id: 6,
      name: r'hasEpg',
      type: IsarType.bool,
    ),
    r'isDeleted': PropertySchema(
      id: 7,
      name: r'isDeleted',
      type: IsarType.bool,
    ),
    r'isFavorite': PropertySchema(
      id: 8,
      name: r'isFavorite',
      type: IsarType.bool,
    ),
    r'isHidden': PropertySchema(
      id: 9,
      name: r'isHidden',
      type: IsarType.bool,
    ),
    r'lastWatched': PropertySchema(
      id: 10,
      name: r'lastWatched',
      type: IsarType.dateTime,
    ),
    r'logoUrl': PropertySchema(
      id: 11,
      name: r'logoUrl',
      type: IsarType.string,
    ),
    r'name': PropertySchema(
      id: 12,
      name: r'name',
      type: IsarType.string,
    ),
    r'playlistId': PropertySchema(
      id: 13,
      name: r'playlistId',
      type: IsarType.long,
    ),
    r'searchTerms': PropertySchema(
      id: 14,
      name: r'searchTerms',
      type: IsarType.stringList,
    ),
    r'streamUrl': PropertySchema(
      id: 15,
      name: r'streamUrl',
      type: IsarType.string,
    ),
    r'tvgId': PropertySchema(
      id: 16,
      name: r'tvgId',
      type: IsarType.string,
    ),
    r'tvgName': PropertySchema(
      id: 17,
      name: r'tvgName',
      type: IsarType.string,
    ),
    r'tvgShift': PropertySchema(
      id: 18,
      name: r'tvgShift',
      type: IsarType.string,
    ),
    r'userNotes': PropertySchema(
      id: 19,
      name: r'userNotes',
      type: IsarType.string,
    )
  },
  estimateSize: _channelCollectionEstimateSize,
  serialize: _channelCollectionSerialize,
  deserialize: _channelCollectionDeserialize,
  deserializeProp: _channelCollectionDeserializeProp,
  idName: r'id',
  indexes: {
    r'searchTerms': IndexSchema(
      id: 255720506161592250,
      name: r'searchTerms',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'searchTerms',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _channelCollectionGetId,
  getLinks: _channelCollectionGetLinks,
  attach: _channelCollectionAttach,
  version: '3.1.0+1',
);

int _channelCollectionEstimateSize(
  ChannelCollection object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.catchupSource;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.groupTitle.length * 3;
  {
    final value = object.logoUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.searchTerms.length * 3;
  {
    for (var i = 0; i < object.searchTerms.length; i++) {
      final value = object.searchTerms[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.streamUrl.length * 3;
  {
    final value = object.tvgId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.tvgName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.tvgShift;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.userNotes;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _channelCollectionSerialize(
  ChannelCollection object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.addedAt);
  writer.writeLong(offsets[1], object.catchupDays);
  writer.writeString(offsets[2], object.catchupSource);
  writer.writeLong(offsets[3], object.customOrder);
  writer.writeString(offsets[4], object.groupTitle);
  writer.writeBool(offsets[5], object.hasCatchup);
  writer.writeBool(offsets[6], object.hasEpg);
  writer.writeBool(offsets[7], object.isDeleted);
  writer.writeBool(offsets[8], object.isFavorite);
  writer.writeBool(offsets[9], object.isHidden);
  writer.writeDateTime(offsets[10], object.lastWatched);
  writer.writeString(offsets[11], object.logoUrl);
  writer.writeString(offsets[12], object.name);
  writer.writeLong(offsets[13], object.playlistId);
  writer.writeStringList(offsets[14], object.searchTerms);
  writer.writeString(offsets[15], object.streamUrl);
  writer.writeString(offsets[16], object.tvgId);
  writer.writeString(offsets[17], object.tvgName);
  writer.writeString(offsets[18], object.tvgShift);
  writer.writeString(offsets[19], object.userNotes);
}

ChannelCollection _channelCollectionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ChannelCollection();
  object.addedAt = reader.readDateTime(offsets[0]);
  object.catchupDays = reader.readLong(offsets[1]);
  object.catchupSource = reader.readStringOrNull(offsets[2]);
  object.customOrder = reader.readLong(offsets[3]);
  object.groupTitle = reader.readString(offsets[4]);
  object.hasCatchup = reader.readBool(offsets[5]);
  object.hasEpg = reader.readBool(offsets[6]);
  object.id = id;
  object.isDeleted = reader.readBool(offsets[7]);
  object.isFavorite = reader.readBool(offsets[8]);
  object.isHidden = reader.readBool(offsets[9]);
  object.lastWatched = reader.readDateTimeOrNull(offsets[10]);
  object.logoUrl = reader.readStringOrNull(offsets[11]);
  object.name = reader.readString(offsets[12]);
  object.playlistId = reader.readLong(offsets[13]);
  object.streamUrl = reader.readString(offsets[15]);
  object.tvgId = reader.readStringOrNull(offsets[16]);
  object.tvgName = reader.readStringOrNull(offsets[17]);
  object.tvgShift = reader.readStringOrNull(offsets[18]);
  object.userNotes = reader.readStringOrNull(offsets[19]);
  return object;
}

P _channelCollectionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readBool(offset)) as P;
    case 6:
      return (reader.readBool(offset)) as P;
    case 7:
      return (reader.readBool(offset)) as P;
    case 8:
      return (reader.readBool(offset)) as P;
    case 9:
      return (reader.readBool(offset)) as P;
    case 10:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 11:
      return (reader.readStringOrNull(offset)) as P;
    case 12:
      return (reader.readString(offset)) as P;
    case 13:
      return (reader.readLong(offset)) as P;
    case 14:
      return (reader.readStringList(offset) ?? []) as P;
    case 15:
      return (reader.readString(offset)) as P;
    case 16:
      return (reader.readStringOrNull(offset)) as P;
    case 17:
      return (reader.readStringOrNull(offset)) as P;
    case 18:
      return (reader.readStringOrNull(offset)) as P;
    case 19:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _channelCollectionGetId(ChannelCollection object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _channelCollectionGetLinks(
    ChannelCollection object) {
  return [];
}

void _channelCollectionAttach(
    IsarCollection<dynamic> col, Id id, ChannelCollection object) {
  object.id = id;
}

extension ChannelCollectionQueryWhereSort
    on QueryBuilder<ChannelCollection, ChannelCollection, QWhere> {
  QueryBuilder<ChannelCollection, ChannelCollection, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ChannelCollectionQueryWhere
    on QueryBuilder<ChannelCollection, ChannelCollection, QWhereClause> {
  QueryBuilder<ChannelCollection, ChannelCollection, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterWhereClause>
      searchTermsEqualTo(List<String> searchTerms) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'searchTerms',
        value: [searchTerms],
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterWhereClause>
      searchTermsNotEqualTo(List<String> searchTerms) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'searchTerms',
              lower: [],
              upper: [searchTerms],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'searchTerms',
              lower: [searchTerms],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'searchTerms',
              lower: [searchTerms],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'searchTerms',
              lower: [],
              upper: [searchTerms],
              includeUpper: false,
            ));
      }
    });
  }
}

extension ChannelCollectionQueryFilter
    on QueryBuilder<ChannelCollection, ChannelCollection, QFilterCondition> {
  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      addedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'addedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      addedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'addedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      addedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'addedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      addedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'addedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupDaysEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'catchupDays',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupDaysGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'catchupDays',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupDaysLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'catchupDays',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupDaysBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'catchupDays',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'catchupSource',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'catchupSource',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'catchupSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'catchupSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'catchupSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'catchupSource',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'catchupSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'catchupSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'catchupSource',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'catchupSource',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'catchupSource',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      catchupSourceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'catchupSource',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      customOrderEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'customOrder',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      customOrderGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'customOrder',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      customOrderLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'customOrder',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      customOrderBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'customOrder',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'groupTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'groupTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'groupTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'groupTitle',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'groupTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'groupTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'groupTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'groupTitle',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'groupTitle',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      groupTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'groupTitle',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      hasCatchupEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasCatchup',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      hasEpgEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasEpg',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      isDeletedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isDeleted',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      isFavoriteEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isFavorite',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      isHiddenEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isHidden',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      lastWatchedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastWatched',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      lastWatchedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastWatched',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      lastWatchedEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastWatched',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      lastWatchedGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastWatched',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      lastWatchedLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastWatched',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      lastWatchedBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastWatched',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'logoUrl',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'logoUrl',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'logoUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'logoUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'logoUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'logoUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'logoUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'logoUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'logoUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'logoUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'logoUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      logoUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'logoUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      playlistIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'playlistId',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      playlistIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'playlistId',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      playlistIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'playlistId',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      playlistIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'playlistId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'searchTerms',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'searchTerms',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'searchTerms',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'searchTerms',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'searchTerms',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'searchTerms',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'searchTerms',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'searchTerms',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'searchTerms',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'searchTerms',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'searchTerms',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'searchTerms',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'searchTerms',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'searchTerms',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'searchTerms',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      searchTermsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'searchTerms',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'streamUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'streamUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'streamUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      streamUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'streamUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'tvgId',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'tvgId',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tvgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tvgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tvgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tvgId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tvgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tvgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tvgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tvgId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tvgId',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tvgId',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'tvgName',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'tvgName',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tvgName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tvgName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tvgName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tvgName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tvgName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tvgName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tvgName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tvgName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tvgName',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tvgName',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'tvgShift',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'tvgShift',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tvgShift',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tvgShift',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tvgShift',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tvgShift',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tvgShift',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tvgShift',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tvgShift',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tvgShift',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tvgShift',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      tvgShiftIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tvgShift',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'userNotes',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'userNotes',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'userNotes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'userNotes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userNotes',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterFilterCondition>
      userNotesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'userNotes',
        value: '',
      ));
    });
  }
}

extension ChannelCollectionQueryObject
    on QueryBuilder<ChannelCollection, ChannelCollection, QFilterCondition> {}

extension ChannelCollectionQueryLinks
    on QueryBuilder<ChannelCollection, ChannelCollection, QFilterCondition> {}

extension ChannelCollectionQuerySortBy
    on QueryBuilder<ChannelCollection, ChannelCollection, QSortBy> {
  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByAddedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'addedAt', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByAddedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'addedAt', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByCatchupDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'catchupDays', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByCatchupDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'catchupDays', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByCatchupSource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'catchupSource', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByCatchupSourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'catchupSource', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByCustomOrder() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customOrder', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByCustomOrderDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customOrder', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByGroupTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'groupTitle', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByGroupTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'groupTitle', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByHasCatchup() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCatchup', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByHasCatchupDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCatchup', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByHasEpg() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasEpg', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByHasEpgDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasEpg', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByIsDeletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByIsHidden() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHidden', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByIsHiddenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHidden', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByLastWatched() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastWatched', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByLastWatchedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastWatched', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByLogoUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'logoUrl', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByLogoUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'logoUrl', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByPlaylistId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playlistId', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByPlaylistIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playlistId', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByStreamUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByStreamUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByTvgId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgId', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByTvgIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgId', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByTvgName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgName', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByTvgNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgName', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByTvgShift() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgShift', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByTvgShiftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgShift', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByUserNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userNotes', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      sortByUserNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userNotes', Sort.desc);
    });
  }
}

extension ChannelCollectionQuerySortThenBy
    on QueryBuilder<ChannelCollection, ChannelCollection, QSortThenBy> {
  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByAddedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'addedAt', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByAddedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'addedAt', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByCatchupDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'catchupDays', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByCatchupDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'catchupDays', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByCatchupSource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'catchupSource', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByCatchupSourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'catchupSource', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByCustomOrder() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customOrder', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByCustomOrderDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'customOrder', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByGroupTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'groupTitle', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByGroupTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'groupTitle', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByHasCatchup() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCatchup', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByHasCatchupDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCatchup', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByHasEpg() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasEpg', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByHasEpgDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasEpg', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByIsDeletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByIsHidden() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHidden', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByIsHiddenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHidden', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByLastWatched() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastWatched', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByLastWatchedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastWatched', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByLogoUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'logoUrl', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByLogoUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'logoUrl', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByPlaylistId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playlistId', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByPlaylistIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playlistId', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByStreamUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByStreamUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByTvgId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgId', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByTvgIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgId', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByTvgName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgName', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByTvgNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgName', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByTvgShift() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgShift', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByTvgShiftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tvgShift', Sort.desc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByUserNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userNotes', Sort.asc);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QAfterSortBy>
      thenByUserNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userNotes', Sort.desc);
    });
  }
}

extension ChannelCollectionQueryWhereDistinct
    on QueryBuilder<ChannelCollection, ChannelCollection, QDistinct> {
  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByAddedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'addedAt');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByCatchupDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'catchupDays');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByCatchupSource({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'catchupSource',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByCustomOrder() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'customOrder');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByGroupTitle({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'groupTitle', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByHasCatchup() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasCatchup');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByHasEpg() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasEpg');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isDeleted');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isFavorite');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByIsHidden() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isHidden');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByLastWatched() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastWatched');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByLogoUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'logoUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByPlaylistId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playlistId');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctBySearchTerms() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'searchTerms');
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByStreamUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'streamUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct> distinctByTvgId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tvgId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByTvgName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tvgName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByTvgShift({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tvgShift', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelCollection, ChannelCollection, QDistinct>
      distinctByUserNotes({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userNotes', caseSensitive: caseSensitive);
    });
  }
}

extension ChannelCollectionQueryProperty
    on QueryBuilder<ChannelCollection, ChannelCollection, QQueryProperty> {
  QueryBuilder<ChannelCollection, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ChannelCollection, DateTime, QQueryOperations>
      addedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'addedAt');
    });
  }

  QueryBuilder<ChannelCollection, int, QQueryOperations> catchupDaysProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'catchupDays');
    });
  }

  QueryBuilder<ChannelCollection, String?, QQueryOperations>
      catchupSourceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'catchupSource');
    });
  }

  QueryBuilder<ChannelCollection, int, QQueryOperations> customOrderProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'customOrder');
    });
  }

  QueryBuilder<ChannelCollection, String, QQueryOperations>
      groupTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'groupTitle');
    });
  }

  QueryBuilder<ChannelCollection, bool, QQueryOperations> hasCatchupProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasCatchup');
    });
  }

  QueryBuilder<ChannelCollection, bool, QQueryOperations> hasEpgProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasEpg');
    });
  }

  QueryBuilder<ChannelCollection, bool, QQueryOperations> isDeletedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isDeleted');
    });
  }

  QueryBuilder<ChannelCollection, bool, QQueryOperations> isFavoriteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isFavorite');
    });
  }

  QueryBuilder<ChannelCollection, bool, QQueryOperations> isHiddenProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isHidden');
    });
  }

  QueryBuilder<ChannelCollection, DateTime?, QQueryOperations>
      lastWatchedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastWatched');
    });
  }

  QueryBuilder<ChannelCollection, String?, QQueryOperations> logoUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'logoUrl');
    });
  }

  QueryBuilder<ChannelCollection, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<ChannelCollection, int, QQueryOperations> playlistIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playlistId');
    });
  }

  QueryBuilder<ChannelCollection, List<String>, QQueryOperations>
      searchTermsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'searchTerms');
    });
  }

  QueryBuilder<ChannelCollection, String, QQueryOperations>
      streamUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'streamUrl');
    });
  }

  QueryBuilder<ChannelCollection, String?, QQueryOperations> tvgIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tvgId');
    });
  }

  QueryBuilder<ChannelCollection, String?, QQueryOperations> tvgNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tvgName');
    });
  }

  QueryBuilder<ChannelCollection, String?, QQueryOperations>
      tvgShiftProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tvgShift');
    });
  }

  QueryBuilder<ChannelCollection, String?, QQueryOperations>
      userNotesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userNotes');
    });
  }
}
