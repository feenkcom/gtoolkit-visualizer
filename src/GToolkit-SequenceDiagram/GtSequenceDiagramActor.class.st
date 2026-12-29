Class {
	#name : #GtSequenceDiagramActor,
	#superclass : #Object,
	#traits : 'TGtSequenceDiagramParticipant',
	#classTraits : 'TGtSequenceDiagramParticipant classTrait',
	#instVars : [
		'name',
		'model',
		'icon',
		'textOnly'
	],
	#category : #'GToolkit-SequenceDiagram-Model'
}

{ #category : #styling }
GtSequenceDiagramActor >> beTextOnly [
	icon := nil.
	textOnly := true
]

{ #category : #testing }
GtSequenceDiagramActor >> hasModel [
	^ model isNotNil
]

{ #category : #accessing }
GtSequenceDiagramActor >> icon [
	^ icon
]

{ #category : #accessing }
GtSequenceDiagramActor >> icon: anIconStencil [
	icon := anIconStencil.
	textOnly := false
]

{ #category : #accessing }
GtSequenceDiagramActor >> initialize [
	super initialize.

	name := 'Actor'
]

{ #category : #testing }
GtSequenceDiagramActor >> isTextOnly [
	^ textOnly == true
]

{ #category : #accessing }
GtSequenceDiagramActor >> model [
	^ model ifNotNil: [ :v | v value ]
]

{ #category : #accessing }
GtSequenceDiagramActor >> model: anObject [
	model := GtSequenceDiagramValue new value: anObject
]

{ #category : #accessing }
GtSequenceDiagramActor >> name [

	^ name
]

{ #category : #accessing }
GtSequenceDiagramActor >> name: anObject [

	name := anObject
]

{ #category : #ui }
GtSequenceDiagramActor >> newParticipatElementUsingBuilder: aBuilder viewModel: aViewModel [
	<return: #BlElement>
	^ aBuilder newActorParticipantForViewModel: aViewModel
]

{ #category : #accessing }
GtSequenceDiagramActor >> printOn: aStream [
	super printOn: aStream.

	aStream
		nextPut: $(;
		nextPutAll: self name;
		nextPut: $)
]
