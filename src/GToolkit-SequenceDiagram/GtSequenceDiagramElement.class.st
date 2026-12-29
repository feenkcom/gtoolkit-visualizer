Class {
	#name : #GtSequenceDiagramElement,
	#superclass : #BrHorizontalGrid,
	#traits : 'TGtWithSequenceDiagramViewModel',
	#classTraits : 'TGtWithSequenceDiagramViewModel classTrait',
	#instVars : [
		'participantSpacing'
	],
	#category : #'GToolkit-SequenceDiagram-UI'
}

{ #category : #'private - updating' }
GtSequenceDiagramElement >> computeElementChildren [
	<return: #GtSequenceDiagramElementChildren>
	| aBuilder |
	aBuilder := GtSequenceDiagramElementChildrenBuilder
			fromSequenceDiagramViewModel: self sequenceDiagramViewModel.
	aBuilder buildWithParticipantSpacing: self participantSpacing.
	^ aBuilder specification
]

{ #category : #initialization }
GtSequenceDiagramElement >> initialize [
	super initialize.
	self initializeAsyncElementFuture.

	self fitContent
]

{ #category : #initialization }
GtSequenceDiagramElement >> initializeAsyncElementFuture [
	self
		withAsyncFutureDo: [ :anAsyncElementFuture | 
			anAsyncElementFuture
				whenError: [ :aPreviewElement :anError | 
					self removeChildren.
					self addChild: anError asDebuggableElement fitContent ];
				whenSuccess: [ :aPreviewElement :aSpecification | self updateElementWithSpecification: aSpecification ] ]
]

{ #category : #'private - announcement handling' }
GtSequenceDiagramElement >> onSequenceDiagramChanged: anAnnouncement [
	self requestElementUpdate
]

{ #category : #'api - sequence diagram view model' }
GtSequenceDiagramElement >> onSequenceDiagramViewModelChanged [
	self requestElementUpdate
]

{ #category : #accessing }
GtSequenceDiagramElement >> participantSpacing [
	"Answer the horizontal spacing override in pixels, or nil for automatic spacing."

	^ participantSpacing
]

{ #category : #accessing }
GtSequenceDiagramElement >> participantSpacing: aNumberOrNil [
	"Set the horizontal spacing in pixels. Nil derives it from the message names."

	participantSpacing = aNumberOrNil ifTrue: [ ^ self ].
	participantSpacing := aNumberOrNil.
	self hasSequenceDiagramViewModel ifTrue: [ self requestElementUpdate ]
]

{ #category : #'private - updating' }
GtSequenceDiagramElement >> requestElementUpdate [
	self
		withAsyncFutureDo: [ :anAsyncElementFuture | anAsyncElementFuture future: [ self computeElementChildren ] ]
]

{ #category : #'api - sequence diagram view model' }
GtSequenceDiagramElement >> subscribeToSequenceDiagramViewModel [
	self sequenceDiagramViewModel weak
		when: GtSequenceDiagramChangedAnnouncement
		send: #onSequenceDiagramChanged:
		to: self
]

{ #category : #'api - sequence diagram view model' }
GtSequenceDiagramElement >> unsubscribeFromSequenceDiagramViewModel [
	self sequenceDiagramViewModel unsubscribe: self
]

{ #category : #'private - updating' }
GtSequenceDiagramElement >> updateElementWithSpecification: aSpecification [
	self removeChildren.
	self columnCount: aSpecification numberOfParticipants.
	self addChildren: aSpecification participantHeaderElements.
	aSpecification messageChildren
		ifNotEmpty: [ aSpecification numberOfParticipants
				timesRepeat: [ self
						addChild: (GtSequenceDiagramVerticalLineElement new
								vExact: GtSequenceDiagramUtility verticalLineSegmetHeight;
								yourself) ] ].

	aSpecification messageChildren
		do: [ :aMessageChild | self addChildren: aMessageChild nodeElements ].

	aSpecification messageChildren
		do: [ :aMessageChild | aMessageChild edgeElement ifNotNil: [ :anElement | self addChild: anElement ] ]
]
